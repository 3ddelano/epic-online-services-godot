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
}

public static class Runtime
{
    private static Node? Node => (Engine.GetMainLoop() as SceneTree)?.Root.GetNodeOrNull("EOSGRuntime");

    public static string LocalProductUserId => Node?.Get("local_product_user_id").AsString() ?? "";

    public static string LocalEpicAccountId => Node?.Get("local_epic_account_id").AsString() ?? "";
}

public static class Results
{
    public static bool IsSuccess(Result result) => result == Result.Success;

    public static bool IsOperationComplete(Result result) => Native.IEOS.Call("is_operation_complete", (long)result).AsBool();

    public static string ToString(Result result) => Enum.GetName(result) ?? ((long)result).ToString();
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

    protected string[] GetStrings(string key) => Has(key) ? Read(key).AsGodotArray().Select(v => v.AsString()).ToArray() : Array.Empty<string>();
    protected long[] GetLongs(string key) => Has(key) ? Read(key).AsGodotArray().Select(v => v.AsInt64()).ToArray() : Array.Empty<long>();

    protected GDictionary[] GetDictionaries(string key) =>
        Has(key) ? Read(key).AsGodotArray().Select(v => v.AsGodotDictionary()).ToArray() : Array.Empty<GDictionary>();

    protected T GetEnum<T>(string key) where T : struct, Enum => (T)Enum.ToObject(typeof(T), GetLong(key));

    protected T? GetStruct<T>(string key, Func<GDictionary, T> make) where T : class => Has(key) ? make(Read(key).AsGodotDictionary()) : null;

    protected T[] GetStructs<T>(string key, Func<GDictionary, T> make) => GetDictionaries(key).Select(make).ToArray();

    protected T? GetHandle<T>(string key, Func<GodotObject, T> make) where T : class
    {
        var native = Has(key) ? Read(key).AsGodotObject() : null;
        return native is null ? null : make(native);
    }

    protected Options? GetOptions(string key)
    {
        var native = Has(key) ? Read(key).AsGodotObject() : null;
        return native is null ? null : new Options(native);
    }
}

public class Data : Values
{
    public Data(GDictionary raw)
    {
        Raw = raw;
    }

    public GDictionary Raw { get; }

    public Result ResultCode => GetEnum<Result>("result_code");

    public bool IsSuccess => ResultCode == Result.Success;

    protected override Variant Read(string key) => Raw.TryGetValue(key, out var value) ? value : default;

    public override string ToString() => Raw.ToString();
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

    protected void Set(string key, Variant value) => Native.Set(key, value);
    protected void Set(string key, string[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void Set(string key, long[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void Set(string key, GDictionary[] value) => Native.Set(key, EOSG.Native.ToArray(value));
    protected void SetEnum<T>(string key, T value) where T : struct, Enum => Native.Set(key, Convert.ToInt64(value));
    protected void SetNullable(string key, Vector3? value) => Native.Set(key, value is { } v ? Variant.From(v) : default);
    protected void SetNullable(string key, Quaternion? value) => Native.Set(key, value is { } v ? Variant.From(v) : default);
    protected void SetHandle(string key, Handle? value) => Native.Set(key, value is null ? default(Variant) : Variant.From(value.Native));
    protected void SetObject(string key, Options? value) => Native.Set(key, value is null ? default(Variant) : Variant.From(value.Native));

    protected T? GetObject<T>(string key, Func<GodotObject, T> make) where T : class
    {
        var native = Has(key) ? Read(key).AsGodotObject() : null;
        return native is null ? null : make(native);
    }
}

public abstract class Handle
{
    protected Handle(GodotObject native)
    {
        Native = native;
    }

    public GodotObject Native { get; }

    protected Variant Call(string method, params Variant[] args) => Native.Call(method, args);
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

    public void OnProgressed(Action<T> handler) => Native.Connect("progressed", Callable.From((GDictionary result) => handler(_make(result))));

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

public sealed class FileTransferRequest : Request<Data>
{
    public FileTransferRequest(Variant native) : base(native, result => new Data(result)) { }

    public void OnReadFileData(Action<GDictionary> handler) => Native.Connect("read_file_data", Callable.From(handler));

    public void OnWriteFileData(Action<GDictionary> handler) => Native.Connect("write_file_data", Callable.From(handler));

    public void OnFileTransferProgress(Action<GDictionary> handler) => Native.Connect("file_transfer_progress", Callable.From(handler));

    public Result CancelRequest() => (Result)Native.Call("cancel_request").AsInt64();
}

public static class Signals
{
    private static readonly Dictionary<(string, Delegate), Callable> Connections = new();

    public static void Add<T>(string signal, Action<T> handler, Func<GDictionary, T> make)
    {
        var callable = Callable.From((GDictionary data) => handler(make(data)));
        Connections[(signal, handler)] = callable;
        Native.IEOS.Connect(signal, callable);
    }

    public static void Remove(string signal, Delegate handler)
    {
        if (Connections.Remove((signal, handler), out var callable) && Native.IEOS.IsConnected(signal, callable))
        {
            Native.IEOS.Disconnect(signal, callable);
        }
    }
}
