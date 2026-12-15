#nullable enable
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Threading.Tasks;
using Godot;
using GArray = Godot.Collections.Array;
using GDictionary = Godot.Collections.Dictionary;

namespace EOSG;

public static class Native
{
    public const string EosScriptPath = "res://addons/epic-online-services-godot/eos.gd";

    private static GodotObject? _ieos;
    private static GDScript? _eos;

    public static GodotObject IEOS => _ieos ??= Engine.GetSingleton("IEOS");
    public static GDScript Eos => _eos ??= GD.Load<GDScript>(EosScriptPath);

    public static GodotObject Class(params string[] path)
    {
        GodotObject current = Eos;
        foreach (var name in path)
        {
            current = current.Get(name).AsGodotObject() ?? throw new ArgumentException($"eos.gd has no class {string.Join(".", path)}");
        }
        return current;
    }

    public static Variant CallStatic(string iface, string cls, string method, params Variant[] args) => Class(iface, cls).Call(method, args);

    public static GArray ToArray(IEnumerable<string> values) => new(values.Select(v => Variant.From(v)));

    public static GArray ToArray(IEnumerable<long> values) => new(values.Select(v => Variant.From(v)));

    public static GArray ToArray(IEnumerable<GDictionary> values) => new(values.Select(v => Variant.From(v)));

    public static T[] Handles<T>(Variant value, Func<GodotObject, T> make) where T : Handle
    {
        using var array = value.AsGodotArray();
        var handles = new List<T>(array.Count);
        foreach (var item in array)
        {
            using (item)
            {
                if (item.AsGodotObject() is { } native)
                {
                    handles.Add(make(native));
                }
            }
        }
        array.Clear();
        value.Dispose();
        return handles.ToArray();
    }
}

public static class Runtime
{
    private static Node? Node => (Engine.GetMainLoop() as SceneTree)?.Root.GetNodeOrNull("EOSGRuntime");

    public static string LocalProductUserId => Node?.Get("local_product_user_id").AsString() ?? "";

    public static string LocalEpicAccountId => Node?.Get("local_epic_account_id").AsString() ?? "";

    public static bool HandleApplicationStatus
    {
        get => Node?.Get("handle_application_status").AsBool() ?? true;
        set => Node?.Set("handle_application_status", value);
    }
}

public static class Results
{
    public static bool IsSuccess(Result result) => result == Result.Success;

    public static bool IsOperationComplete(Result result) => Native.IEOS.Call("is_operation_complete", (long)result).AsBool();

    public static string ToString(Result result) => Enum.GetName(result) ?? ((long)result).ToString();
}

internal static class ObjectString
{
    private const int MaxStringLength = 64;

    public static string TypeName(Type type)
    {
        var name = type.IsGenericType ? type.Name[..type.Name.IndexOf('`')] : type.Name;
        for (var outer = type.DeclaringType; outer is not null; outer = outer.DeclaringType)
        {
            name = $"{outer.Name}.{name}";
        }
        return name;
    }

    public static string Describe(Type type, GDictionary values, Func<string, string?> fieldText)
    {
        var parts = values.Select(pair =>
        {
            var key = pair.Key.AsString();
            var text = pair.Value.VariantType == Variant.Type.Nil ? null : fieldText(key);
            return $"{key}={text ?? (key == "result_code" ? Results.ToString((Result)pair.Value.AsInt64()) : Value(pair.Value))}";
        });
        return $"{TypeName(type)}({string.Join(", ", parts)})";
    }

    public static string List<T>(T[] items) => $"[{string.Join(", ", items.Select(item => item?.ToString()))}]";

    public static string Rename(Type type, string text)
    {
        var open = text.IndexOf('(');
        return open < 0 ? text : TypeName(type) + text[open..];
    }

    private static string Value(Variant value) => value.VariantType switch
    {
        Variant.Type.String or Variant.Type.StringName => Quote(value.AsString()),
        Variant.Type.Array => $"[{string.Join(", ", value.AsGodotArray().Select(Value))}]",
        Variant.Type.Dictionary => $"{{{string.Join(", ", value.AsGodotDictionary().Select(pair => $"{Value(pair.Key)}: {Value(pair.Value)}"))}}}",
        Variant.Type.Object => value.AsGodotObject() is { } native && GodotObject.IsInstanceValid(native) ? native.ToString() : "null",
        _ => value.AsString(),
    };

    private static string Quote(string text)
    {
        if (text.Length > MaxStringLength)
        {
            text = text[..(MaxStringLength - 3)] + "...";
        }
        return $"\"{text.CEscape()}\"";
    }
}

public abstract class Values
{
    protected abstract Variant Read(string key);

    protected bool Has(string key)
    {
        var value = Read(key);
        return value.VariantType != Variant.Type.Nil;
    }

    protected string GetString(string key) => Has(key) ? Read(key).AsString() : "";
    protected bool GetBool(string key) => Has(key) && Read(key).AsBool();
    protected int GetInt(string key) => Has(key) ? Read(key).AsInt32() : 0;
    protected long GetLong(string key) => Has(key) ? Read(key).AsInt64() : 0;
    protected double GetDouble(string key) => Has(key) ? Read(key).AsDouble() : 0;
    protected Vector3 GetVector3(string key) => Has(key) ? Read(key).AsVector3() : default;
    protected Quaternion GetQuaternion(string key) => Has(key) ? Read(key).AsQuaternion() : Quaternion.Identity;
    protected Vector3? GetNullableVector3(string key) => Has(key) ? Read(key).AsVector3() : null;
    protected Quaternion? GetNullableQuaternion(string key) => Has(key) ? Read(key).AsQuaternion() : null;
    protected byte[] GetBytes(string key) => Has(key) ? Read(key).AsByteArray() : Array.Empty<byte>();
    protected Variant GetVariant(string key) => Read(key);
    protected GDictionary GetDictionary(string key) => Has(key) ? Read(key).AsGodotDictionary() : new GDictionary();

    protected string[] GetStrings(string key) => Has(key) ? Read(key).AsStringArray() : Array.Empty<string>();
    protected long[] GetLongs(string key) => Has(key) ? Read(key).AsInt64Array() : Array.Empty<long>();
    protected int[] GetInts(string key) => Has(key) ? Read(key).AsInt32Array() : Array.Empty<int>();

    protected GDictionary[] GetDictionaries(string key) =>
        Has(key) ? Read(key).AsGodotArray().Select(v => v.AsGodotDictionary()).ToArray() : Array.Empty<GDictionary>();

    protected T GetEnum<T>(string key) where T : struct, Enum => (T)Enum.ToObject(typeof(T), GetLong(key));

    protected T? GetStruct<T>(string key, Func<GDictionary, T> make) where T : class => Has(key) ? make(Read(key).AsGodotDictionary()) : null;

    protected T[] GetStructs<T>(string key, Func<GDictionary, T> make) => GetDictionaries(key).Select(make).ToArray();

    protected T? GetHandle<T>(string key, Func<GodotObject, T> make) where T : Handle => ReadHandle(key, native => make(native)) as T;

    protected virtual Handle? ReadHandle(string key, Func<GodotObject, Handle> make)
    {
        using var value = Read(key);
        return value.VariantType == Variant.Type.Object && value.AsGodotObject() is { } native ? make(native) : null;
    }
}

public class Data : Values
{
    private Dictionary<string, Handle?>? _handles;

    public Data(GDictionary raw)
    {
        Raw = raw;
    }

    public GDictionary Raw { get; }

    protected override Variant Read(string key) => Raw.TryGetValue(key, out var value) ? value : default;

    protected override Handle? ReadHandle(string key, Func<GodotObject, Handle> make)
    {
        _handles ??= new Dictionary<string, Handle?>();
        if (!_handles.TryGetValue(key, out var handle))
        {
            handle = base.ReadHandle(key, make);
            if (handle is not null)
            {
                handle.Disposing += () => Raw.Remove(key);
            }
            _handles[key] = handle;
        }
        return handle;
    }

    public override string ToString() => ObjectString.Describe(GetType(), Raw, FieldText);

    protected virtual string? FieldText(string key) => null;
}

public class CallResult : Data
{
    public CallResult(GDictionary raw) : base(raw) { }

    public Result ResultCode => GetEnum<Result>("result_code");

    public bool IsSuccess => ResultCode == Result.Success;
}

public class Options : Values
{
    public Options(string iface, string cls)
    {
        Native = Native_(iface, cls);
    }

    public Options(GodotObject native)
    {
        Native = native;
    }

    public GodotObject Native { get; }

    public Variant this[string key]
    {
        get => Native.Get(key);
        set => Native.Set(key, value);
    }

    private static GodotObject Native_(string iface, string cls) =>
        EOSG.Native.Class(iface, cls).Call("new").AsGodotObject() ?? throw new ArgumentException($"eos.gd has no class {iface}.{cls}");

    protected override Variant Read(string key) => Native.Get(key);

    public override string ToString() => ObjectString.Rename(GetType(), Native.Call("to_string").AsString());

    protected void Set(string key, Variant value) => Native.Set(key, value);
    protected void Set(string key, string[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void Set(string key, long[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void Set(string key, GDictionary[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void SetEnum<T>(string key, T value) where T : struct, Enum => Native.Set(key, Convert.ToInt64(value));
    protected void SetNullable(string key, Vector3? value) => Native.Set(key, value is { } v ? Variant.From(v) : default);
    protected void SetNullable(string key, Quaternion? value) => Native.Set(key, value is { } v ? Variant.From(v) : default);
    protected void SetHandle(string key, Handle? value) => SetObject(key, value?.Native);
    protected void SetObject(string key, Options? value) => SetObject(key, value?.Native);

    private void SetObject(string key, GodotObject? value)
    {
        using var variant = value is null ? default : Variant.From(value);
        Native.Set(key, variant);
    }

    protected T? GetObject<T>(string key, Func<GodotObject, T> make) where T : class
    {
        var native = Has(key) ? Read(key).AsGodotObject() : null;
        return native is null ? null : make(native);
    }
}

public abstract class Handle : IDisposable
{
    protected Handle(GodotObject native)
    {
        Native = native;
    }

    public GodotObject Native { get; }

    public bool IsDisposed { get; private set; }

    internal event Action? Disposing;

    protected Variant Call(string method, params Variant[] args) =>
        IsDisposed ? throw new ObjectDisposedException(GetType().Name) : Native.Call(method, args);

    public void Dispose()
    {
        if (IsDisposed)
        {
            return;
        }
        IsDisposed = true;
        Disposing?.Invoke();
        Disposing = null;
        Native.Dispose();
        GC.SuppressFinalize(this);
    }
}

public sealed class ContinuanceToken : Handle
{
    public ContinuanceToken(GodotObject native) : base(native) { }
}

public class Request<T>
{
    private readonly Func<GDictionary, T> _make;

    public Request(Variant native, Func<GDictionary, T> make)
    {
        Native = native.AsGodotObject();
        _make = make;
    }

    public GodotObject Native { get; }

    public bool IsDone => Native.Call("is_done").AsBool();

    public T Result => _make(Native.Call("get_result").AsGodotDictionary());

    public event Action<T> Progressed
    {
        add => Signals.Connect(Native, "progressed", value, live => Callable.From((GDictionary result) =>
        {
            if (live())
            {
                value(_make(result));
            }
        }));
        remove => Signals.Disconnect(Native, "progressed", value);
    }

    [Obsolete("Use the Progressed event instead.")]
    public void OnProgressed(Action<T> handler) => Progressed += handler;

    public async Task<T> Completed()
    {
        if (!IsDone)
        {
            await Native.ToSignal(Native, "completed");
        }
        return Result;
    }

    public TaskAwaiter<T> GetAwaiter() => Completed().GetAwaiter();
}

public sealed class FileTransferRequest<T> : Request<T>
{
    public FileTransferRequest(Variant native, Func<GDictionary, T> make) : base(native, make) { }

    public event Action<ReadFileDataInfo> ReadFileData
    {
        add => Connect("read_file_data", value, d => new ReadFileDataInfo(d));
        remove => Signals.Disconnect(Native, "read_file_data", value);
    }

    public event Action<WriteFileDataInfo> WriteFileData
    {
        add => Connect("write_file_data", value, d => new WriteFileDataInfo(d));
        remove => Signals.Disconnect(Native, "write_file_data", value);
    }

    public event Action<FileTransferProgressInfo> FileTransferProgress
    {
        add => Connect("file_transfer_progress", value, d => new FileTransferProgressInfo(d));
        remove => Signals.Disconnect(Native, "file_transfer_progress", value);
    }

    [Obsolete("Use the ReadFileData event instead.")]
    public void OnReadFileData(Action<GDictionary> handler) => ReadFileData += info => handler(info.Raw);

    [Obsolete("Use the WriteFileData event instead.")]
    public void OnWriteFileData(Action<GDictionary> handler) => WriteFileData += info => handler(info.Raw);

    [Obsolete("Use the FileTransferProgress event instead.")]
    public void OnFileTransferProgress(Action<GDictionary> handler) => FileTransferProgress += info => handler(info.Raw);

    private void Connect<TInfo>(string signal, Action<TInfo> handler, Func<GDictionary, TInfo> make) =>
        Signals.Connect(Native, signal, handler, live => Callable.From((GDictionary data) =>
        {
            if (live())
            {
                handler(make(data));
            }
        }));

    public Result CancelRequest() => (Result)Native.Call("cancel_request").AsInt64();
}

public sealed class ReadFileDataInfo : Data
{
    public ReadFileDataInfo(GDictionary raw) : base(raw) { }
    public string LocalUserId => GetString("local_user_id");
    public string Filename => GetString("filename");
    public long TotalFileSizeBytes => GetLong("total_file_size_bytes");
    public bool IsLastChunk => GetBool("is_last_chunk");
    public long DataChunkLengthBytes => GetLong("data_chunk_length_bytes");
    public byte[] DataChunk => GetBytes("data_chunk");
}

public sealed class WriteFileDataInfo : Data
{
    public WriteFileDataInfo(GDictionary raw) : base(raw) { }
    public string LocalUserId => GetString("local_user_id");
    public string Filename => GetString("filename");
    public long DataBufferLengthBytes => GetLong("data_buffer_length_bytes");
}

public sealed class FileTransferProgressInfo : Data
{
    public FileTransferProgressInfo(GDictionary raw) : base(raw) { }
    public string LocalUserId => GetString("local_user_id");
    public string Filename => GetString("filename");
    public long BytesTransferred => GetLong("bytes_transferred");
    public long TotalFileSizeBytes => GetLong("total_file_size_bytes");
}

public static class Signals
{
    private static readonly Dictionary<(ulong, string, Delegate), List<Callable>> Connections = new();

    public static void Add<T>(string signal, Action<T> handler, Func<GDictionary, T> make) =>
        Connect(Native.IEOS, signal, handler, live => Callable.From((GDictionary data) =>
        {
            if (live())
            {
                handler(make(data));
            }
        }));

    public static void Remove(string signal, Delegate handler) => Disconnect(Native.IEOS, signal, handler);

    public static void Connect(GodotObject source, string signal, Delegate handler, Func<Func<bool>, Callable> make)
    {
        Prune();
        var key = (source.GetInstanceId(), signal, handler);
        var callable = default(Callable);
        callable = make(() => Live(source, key, callable));
        if (!Connections.TryGetValue(key, out var callables))
        {
            callables = new List<Callable>();
            Connections[key] = callables;
        }
        callables.Add(callable);
        source.Connect(signal, callable);
    }

    public static void Disconnect(GodotObject source, string signal, Delegate handler)
    {
        var key = (source.GetInstanceId(), signal, handler);
        if (Connections.TryGetValue(key, out var callables) && callables.Count > 0)
        {
            Drop(source, key, callables[^1]);
        }
    }

    private static bool Live(GodotObject source, (ulong, string, Delegate) key, Callable callable)
    {
        if (key.Item3.Target is not GodotObject subscriber || GodotObject.IsInstanceValid(subscriber))
        {
            return true;
        }
        Drop(source, key, callable);
        return false;
    }

    private static void Drop(GodotObject source, (ulong, string, Delegate) key, Callable callable)
    {
        if (Connections.TryGetValue(key, out var callables))
        {
            callables.Remove(callable);
            if (callables.Count == 0)
            {
                Connections.Remove(key);
            }
        }
        if (GodotObject.IsInstanceValid(source) && source.IsConnected(key.Item2, callable))
        {
            source.Disconnect(key.Item2, callable);
        }
    }

    private static void Prune()
    {
        foreach (var (key, callables) in Connections.ToArray())
        {
            var source = GodotObject.InstanceFromId(key.Item1);
            if (source is null)
            {
                Connections.Remove(key);
            }
            else if (key.Item3.Target is GodotObject subscriber && !GodotObject.IsInstanceValid(subscriber))
            {
                foreach (var callable in callables.ToArray())
                {
                    Drop(source, key, callable);
                }
            }
        }
    }
}

public static class Heos
{
    public const string UtilScriptPath = "res://addons/epic-online-services-godot/heos/hutil.gd";

    private static readonly Dictionary<string, GDScript> Scripts = new();

    public static Node Autoload(string name) =>
        (Engine.GetMainLoop() as SceneTree)?.Root.GetNodeOrNull(name)
        ?? throw new InvalidOperationException($"The {name} autoload is missing, enable the Epic Online Services Godot plugin");

    public static GDScript Script(string path)
    {
        if (!Scripts.TryGetValue(path, out var script) || !GodotObject.IsInstanceValid(script))
        {
            script = GD.Load<GDScript>(path);
            Scripts[path] = script;
        }
        return script;
    }

    public static GodotObject New(string path) => Script(path).New().AsGodotObject();

    public static async Task<Variant> Await(GodotObject target, Variant value)
    {
        var state = value.VariantType == Variant.Type.Object ? value.AsGodotObject() : null;
        if (state is null || state.GetClass() != "GDScriptFunctionState")
        {
            return value;
        }
        var done = new TaskCompletionSource<Variant>();
        var completed = Callable.From((Variant result) => { done.TrySetResult(result); });
        var tree = Engine.GetMainLoop() as SceneTree;
        var watch = Callable.From(() =>
        {
            if (!GodotObject.IsInstanceValid(target))
            {
                done.TrySetResult(default);
            }
        });
        state.Connect("completed", completed);
        tree?.Connect(SceneTree.SignalName.ProcessFrame, watch);
        try
        {
            return await done.Task;
        }
        finally
        {
            if (GodotObject.IsInstanceValid(tree) && tree!.IsConnected(SceneTree.SignalName.ProcessFrame, watch))
            {
                tree.Disconnect(SceneTree.SignalName.ProcessFrame, watch);
            }
            if (GodotObject.IsInstanceValid(state) && state.IsConnected("completed", completed))
            {
                state.Disconnect("completed", completed);
            }
        }
    }

    public static Variant Call(GodotObject target, string method, params Variant?[] args)
    {
        var count = args.Length;
        while (count > 0 && args[count - 1] is null)
        {
            count--;
        }
        var values = new Variant[count];
        for (var i = 0; i < count; i++)
        {
            values[i] = args[i] ?? throw new ArgumentException($"{method}: pass every argument before the last one you pass");
        }
        return target.Call(method, values);
    }

    public static Variant Strings(IEnumerable<string> values) => values as string[] ?? values.ToArray();

    public static Variant Typed<T>(Variant.Type type, IEnumerable<T> values, Func<T, Variant> convert) =>
        Script(UtilScriptPath).Call("_typed_array", new GArray(values.Select(convert)), (long)type);

    public static T? Object<T>(Variant value, Func<GodotObject, T> make) where T : class
    {
        var native = value.VariantType == Variant.Type.Object ? value.AsGodotObject() : null;
        return native is null ? null : make(native);
    }

    public static IReadOnlyList<T> List<T>(Variant value, Func<Variant, T> make) =>
        value.VariantType == Variant.Type.Array ? value.AsGodotArray().Select(make).ToArray() : Array.Empty<T>();

    public static IReadOnlyList<T> Objects<T>(Variant value, Func<GodotObject, T> make) =>
        value.VariantType == Variant.Type.Array
            ? value.AsGodotArray().Select(v => v.AsGodotObject()).OfType<GodotObject>().Select(make).ToArray()
            : Array.Empty<T>();

    public static Variant From(HObject? value) => value is null ? default : Variant.From(value.Native);

    public static Variant From(Handle? value) => value is null ? default : Variant.From(value.Native);

    public static Variant From(Options? value) => value is null ? default : Variant.From(value.Native);

    public static Variant From(GodotObject? value) => value is null ? default : Variant.From(value);
}

public abstract class HObject : IEquatable<HObject>
{
    private readonly ulong _instanceId;

    protected HObject(GodotObject native)
    {
        Native = native;
        _instanceId = native.GetInstanceId();
    }

    public GodotObject Native { get; }

    public bool Equals(HObject? other) => other is not null && other._instanceId == _instanceId;

    public override bool Equals(object? obj) => obj is HObject other && Equals(other);

    public override int GetHashCode() => _instanceId.GetHashCode();

    public static bool operator ==(HObject? left, HObject? right) => left is null ? right is null : left.Equals(right);

    public static bool operator !=(HObject? left, HObject? right) => !(left == right);

    public override string ToString() => Native.Call("to_string").AsString();
}
