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
        Action<string, Result>? heos = null;
        Run("heos lambda", () => LambdaHandler("heos",
            count => { heos = (_, _) => count(); HPlatform.OperationFailed += heos; },
            _ => HPlatform.OperationFailed -= heos,
            EmitOperationFailed));
        GD.Print($"{Mark}done {_failures.Count}");
        GetTree().Quit(_failures.Count == 0 ? 0 : 1);
    }
}
