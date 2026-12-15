#nullable enable
using System;
using System.Collections.Generic;
using System.Threading.Tasks;
using EOSG;
using Godot;
using GDictionary = Godot.Collections.Dictionary;

namespace EOSGRuntimeTests;

public partial class Subscriber : Node
{
    public int Calls;

    public void OnLobbyUpdate(Lobby.LobbyUpdateReceivedInfo info) => Calls += Name.IsEmpty ? 0 : 1;

    public void OnOperationFailed(string operation, Result resultCode) => Calls += Name.IsEmpty ? 0 : 1;
}

public partial class RuntimeTests : Node
{
    public const string Mark = "CSHARP_RUNTIME ";
    private const string LobbySignal = "lobby_interface_lobby_update_received";

    private int _calls;
    private readonly List<string> _failures = new();

    private void OnLobbyUpdate(Lobby.LobbyUpdateReceivedInfo info) => _calls++;

    private void OnOperationFailed(string operation, Result resultCode) => _calls++;

    private int EmitLobbyUpdate()
    {
        _calls = 0;
        Native.IEOS.EmitSignal(LobbySignal, new GDictionary { { "lobby_id", "lobby" } });
        return _calls;
    }

    private int EmitOperationFailed()
    {
        _calls = 0;
        HPlatform.Node.EmitSignal("operation_failed", "Test.operation", (long)Result.NotFound);
        return _calls;
    }

    private void Expect(string name, object actual, object expected)
    {
        if (Equals(actual, expected))
        {
            GD.Print($"{Mark}pass {name}");
            return;
        }
        _failures.Add(name);
        GD.Print($"{Mark}fail {name} got {actual}, expected {expected}");
    }

    private void Run(string name, Action test)
    {
        try
        {
            test();
        }
        catch (Exception error)
        {
            _failures.Add(name);
            GD.Print($"{Mark}fail {name} threw {error.GetType().Name}: {error.Message}");
        }
    }

    private async Task RunAsync(string name, Func<Task> test)
    {
        try
        {
            await test();
        }
        catch (Exception error)
        {
            _failures.Add(name);
            GD.Print($"{Mark}fail {name} threw {error.GetType().Name}: {error.Message}");
        }
    }

    private static GodotObject NewScript(string source)
    {
        var script = new GDScript { SourceCode = source };
        script.Reload();
        return script.New().AsGodotObject();
    }

    private async Task NextFrame() => await ToSignal(GetTree(), SceneTree.SignalName.ProcessFrame);

    private async Task RequestAwait()
    {
        var request = new Request<Lobby.DestroyLobbyResult>(NewNative("EOSGRequest"), d => new Lobby.DestroyLobbyResult(d));
        var awaited = false;
        async Task Wait()
        {
            await request;
            awaited = true;
        }
        var task = Wait();
        await NextFrame();
        Expect("awaiting a request waits for completed", awaited, false);
        request.Native.EmitSignal("completed", new GDictionary { { "result_code", (long)Result.Success } });
        await task;
        Expect("awaiting a request ends when completed is emitted", awaited, true);
    }

    private async Task HeosAwait()
    {
        var node = (Node)NewScript("extends Node\n\nfunc echo(value: int) -> int:\n\tawait get_tree().process_frame\n\treturn value\n");
        AddChild(node);
        Expect("Heos.Await returns what the coroutine returns", (await Heos.Await(node, node.Call("echo", 7))).AsInt64(), 7L);
        Expect("Heos.Await passes a plain value through", (await Heos.Await(node, 3)).AsInt64(), 3L);
        var waiter = NewScript("extends RefCounted\n\nsignal never\n\nfunc wait() -> int:\n\tawait never\n\treturn 1\n");
        var pending = Heos.Await(node, waiter.Call("wait"));
        node.QueueFree();
        var freed = await pending;
        Expect("Heos.Await ends when its object is freed", freed.VariantType, Variant.Type.Nil);
    }

    private void HeosCall()
    {
        var target = NewScript("extends RefCounted\n\nfunc pair(a: int = 1, b: int = 2) -> int:\n\treturn a * 10 + b\n");
        Expect("Heos.Call passes every value", Heos.Call(target, "pair", 3, 4).AsInt64(), 34L);
        Expect("Heos.Call drops trailing nulls so the defaults apply", Heos.Call(target, "pair", 3, null).AsInt64(), 32L);
        Expect("Heos.Call with only nulls calls without arguments", Heos.Call(target, "pair", null, null).AsInt64(), 12L);
        var threw = false;
        try
        {
            Heos.Call(target, "pair", null, 4);
        }
        catch (ArgumentException)
        {
            threw = true;
        }
        Expect("Heos.Call rejects a null before a value", threw, true);
    }

    private void DuplicateHandlers(string kind, Action add, Action remove, Func<int> emit, GodotObject source, string signal)
    {
        var connected = source.GetSignalConnectionList(signal).Count;
        add();
        add();
        Expect($"{kind} handler added twice is called twice", emit(), 2);
        remove();
        Expect($"{kind} handler removed once is called once", emit(), 1);
        remove();
        Expect($"{kind} handler removed twice is not called", emit(), 0);
        remove();
        Expect($"{kind} extra removal is ignored", emit(), 0);
        Expect($"{kind} removal leaves no connection", source.GetSignalConnectionList(signal).Count, connected);
    }

    private void FreedSubscriber(string kind, Action<Subscriber> add, Func<int> emit, GodotObject source, string signal)
    {
        var connected = source.GetSignalConnectionList(signal).Count;
        var subscriber = new Subscriber();
        AddChild(subscriber);
        add(subscriber);
        emit();
        Expect($"{kind} live subscriber is called", subscriber.Calls, 1);
        subscriber.Free();
        emit();
        emit();
        Expect($"{kind} freed subscriber is disconnected", source.GetSignalConnectionList(signal).Count, connected);
    }

    private void LambdaHandler(string kind, Action<Action> add, Action<Action> remove, Func<int> emit)
    {
        var calls = 0;
        Action count = () => calls++;
        add(count);
        emit();
        Expect($"{kind} lambda handler is called", calls, 1);
        remove(count);
        emit();
        Expect($"{kind} removed lambda handler is not called", calls, 1);
    }

    private static GodotObject NewNative(string cls)
    {
        using var value = ClassDB.Instantiate(cls);
        return value.AsGodotObject();
    }

    private static void Put(GDictionary dictionary, string key, GodotObject value)
    {
        using var variant = Variant.From(value);
        dictionary[key] = variant;
    }

    private static void Append(Godot.Collections.Array array, GodotObject value)
    {
        using var variant = Variant.From(value);
        array.Add(variant);
    }

    private static bool Exists(ulong id) => GodotObject.InstanceFromId(id) is not null;

    private void DisposeHandle()
    {
        var details = new Lobby.LobbyDetails(NewNative("EOSGLobbyDetails"));
        var id = details.Native.GetInstanceId();
        details.Dispose();
        Expect("disposed handle reports it", details.IsDisposed, true);
        Expect("disposed handle frees its native object", Exists(id), false);
        var threw = false;
        try
        {
            details.GetMemberCount();
        }
        catch (ObjectDisposedException)
        {
            threw = true;
        }
        Expect("disposed handle throws ObjectDisposedException", threw, true);
        details.Dispose();
    }

    private void DisposeResultHandle()
    {
        var raw = new GDictionary { { "result_code", (long)Result.Success } };
        Put(raw, "lobby_details", NewNative("EOSGLobbyDetails"));
        var result = new Lobby.CopyLobbyDetailsHandleResult(raw);
        var details = result.LobbyDetails!;
        Expect("result returns the same handle wrapper", ReferenceEquals(details, result.LobbyDetails), true);
        var id = details.Native.GetInstanceId();
        details.Dispose();
        Expect("disposed result handle leaves Raw", result.Raw.ContainsKey("lobby_details"), false);
        Expect("disposed result handle frees its native object", Exists(id), false);
    }

    private void DisposeHandleArray()
    {
        var natives = new Godot.Collections.Array();
        Append(natives, NewNative("EOSGLobbyDetails"));
        Append(natives, NewNative("EOSGLobbyDetails"));
        var handles = Native.Handles(natives, o => new Lobby.LobbyDetails(o));
        Expect("handle array keeps every item", handles.Length, 2);
        var ids = Array.ConvertAll(handles, h => h.Native.GetInstanceId());
        foreach (var handle in handles)
        {
            handle.Dispose();
        }
        Expect("disposed handles from an array free their native objects", Array.Exists(ids, Exists), false);
    }

    private void RequestProgressed()
    {
        var request = new Request<Lobby.CreateLobbyResult>(NewNative("EOSGRequest"), d => new Lobby.CreateLobbyResult(d));
        var calls = 0;
        Action<Lobby.CreateLobbyResult> handler = result => calls += result.ResultCode == Result.OperationWillRetry ? 1 : 100;
        request.Progressed += handler;
        request.Native.EmitSignal("progressed", new GDictionary { { "result_code", (long)Result.OperationWillRetry } });
        request.Progressed -= handler;
        request.Native.EmitSignal("progressed", new GDictionary { { "result_code", (long)Result.OperationWillRetry } });
        Expect("Progressed is typed and can be removed", calls, 1);
    }

    private void FileTransferEvents()
    {
        var request = new FileTransferRequest<PlayerDataStorage.ReadFileResult>(NewNative("EOSGPlayerDataStorageFileTransferRequest"), d => new PlayerDataStorage.ReadFileResult(d));
        var chunks = 0;
        var progress = 0L;
        Action<ReadFileDataInfo> onData = info => chunks += info.DataChunk.Length + (info.IsLastChunk ? 10 : 0);
        Action<FileTransferProgressInfo> onProgress = info => progress = info.BytesTransferred;
        request.ReadFileData += onData;
        request.FileTransferProgress += onProgress;
        request.Native.EmitSignal("read_file_data", new GDictionary { { "data_chunk", new byte[] { 1, 2, 3 } }, { "is_last_chunk", true } });
        request.Native.EmitSignal("file_transfer_progress", new GDictionary { { "bytes_transferred", 3L } });
        request.ReadFileData -= onData;
        request.Native.EmitSignal("read_file_data", new GDictionary { { "data_chunk", new byte[] { 1 } } });
        Expect("ReadFileData is typed and can be removed", chunks, 13);
        Expect("FileTransferProgress is typed", progress, 3L);
    }

    private void ResultBase()
    {
        Expect("results have a result code", typeof(CallResult).IsAssignableFrom(typeof(Lobby.CreateLobbyResult)), true);
        Expect("plain data has no result code", typeof(CallResult).IsAssignableFrom(typeof(Lobby.LobbyDetailsInfo)), false);
        Expect("notifications have no result code", typeof(CallResult).IsAssignableFrom(typeof(Lobby.LobbyUpdateReceivedInfo)), false);
    }

    private void ReadableToString()
    {
        var options = new Lobby.CreateLobbyOptions { BucketId = "eosg:test", MaxLobbyMembers = 4, PermissionLevel = Lobby.LobbyPermissionLevel.JoinViaPresence };
        var gdscript = options.Native.Call("to_string").AsString();
        Expect("options print like GDScript with the C# type name", options.ToString(), "Lobby.CreateLobbyOptions" + gdscript["EOS.Lobby.CreateLobbyOptions".Length..]);
        Expect("options print their values", options.ToString().Contains("bucket_id=\"eosg:test\"") && options.ToString().Contains("permission_level=JoinViaPresence"), true);
        var raw = new GDictionary { { "result_code", (long)Result.NotFound }, { "lobby_id", new string('a', 70) }, { "ids", new Godot.Collections.Array { "x", 2 } } };
        Expect("results print their type, result code name and values", new Lobby.CreateLobbyResult(raw).ToString(),
            $"Lobby.CreateLobbyResult(result_code=NotFound, lobby_id=\"{new string('a', 61)}...\", ids=[\"x\", 2])");
        var info = new Lobby.LobbyDetailsInfo(new GDictionary { { "lobby_id", "l" }, { "permission_level", (long)Lobby.LobbyPermissionLevel.JoinViaPresence } });
        Expect("structs print enum names", info.ToString(), "Lobby.LobbyDetailsInfo(lobby_id=\"l\", permission_level=JoinViaPresence)");
        Expect("an enum value without a name prints its number", new Lobby.LobbyDetailsInfo(new GDictionary { { "permission_level", 99L } }).ToString(), "Lobby.LobbyDetailsInfo(permission_level=99)");
        var attribute = new GDictionary { { "data", new GDictionary { { "key", "k" } } }, { "visibility", (long)Lobby.LobbyAttributeVisibility.Private } };
        Expect("nested structs print their type and enum names", new Lobby.Attribute(attribute).ToString(), "Lobby.Attribute(data=Lobby.AttributeData(key=\"k\"), visibility=Private)");
        var changed = new GDictionary { { "is_connected", false }, { "disconnect_reason", (long)Result.NoConnection } };
        Expect("notifications print enum names", new Lobby.RtcRoomConnectionChangedInfo(changed).ToString(), "Lobby.RtcRoomConnectionChangedInfo(is_connected=false, disconnect_reason=NoConnection)");
    }

    public override async void _Ready()
    {
        Run("low-level duplicates", () => DuplicateHandlers("low-level",
            () => Lobby.LobbyInterface.LobbyUpdateReceived += OnLobbyUpdate,
            () => Lobby.LobbyInterface.LobbyUpdateReceived -= OnLobbyUpdate,
            EmitLobbyUpdate, Native.IEOS, LobbySignal));
        Run("heos duplicates", () => DuplicateHandlers("heos",
            () => HPlatform.OperationFailed += OnOperationFailed,
            () => HPlatform.OperationFailed -= OnOperationFailed,
            EmitOperationFailed, HPlatform.Node, "operation_failed"));
        Run("low-level freed subscriber", () => FreedSubscriber("low-level",
            subscriber => Lobby.LobbyInterface.LobbyUpdateReceived += subscriber.OnLobbyUpdate,
            EmitLobbyUpdate, Native.IEOS, LobbySignal));
        Run("heos freed subscriber", () => FreedSubscriber("heos",
            subscriber => HPlatform.OperationFailed += subscriber.OnOperationFailed,
            EmitOperationFailed, HPlatform.Node, "operation_failed"));
        Action<Lobby.LobbyUpdateReceivedInfo>? lowLevel = null;
        Run("low-level lambda", () => LambdaHandler("low-level",
            count => { lowLevel = _ => count(); Lobby.LobbyInterface.LobbyUpdateReceived += lowLevel; },
            _ => Lobby.LobbyInterface.LobbyUpdateReceived -= lowLevel,
            EmitLobbyUpdate));
        HPlatform.OperationFailedEventHandler? heos = null;
        Run("heos lambda", () => LambdaHandler("heos",
            count => { heos = (_, _) => count(); HPlatform.OperationFailed += heos; },
            _ => HPlatform.OperationFailed -= heos,
            EmitOperationFailed));
        Run("handle dispose", DisposeHandle);
        Run("result handle dispose", DisposeResultHandle);
        Run("handle array dispose", DisposeHandleArray);
        Run("request progressed", RequestProgressed);
        Run("file transfer events", FileTransferEvents);
        Run("result base", ResultBase);
        Run("readable ToString", ReadableToString);
        Run("heos call", HeosCall);
        await RunAsync("request await", RequestAwait);
        await RunAsync("heos await", HeosAwait);
        GD.Print($"{Mark}done {_failures.Count}");
        GetTree().Quit(_failures.Count == 0 ? 0 : 1);
    }
}
