#nullable enable
using System;
using System.Collections.Generic;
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

    public override void _Ready()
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
        GD.Print($"{Mark}done {_failures.Count}");
        GetTree().Quit(_failures.Count == 0 ? 0 : 1);
    }
}
