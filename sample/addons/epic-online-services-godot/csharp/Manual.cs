#nullable enable
using Godot;
using GDictionary = Godot.Collections.Dictionary;

namespace EOSG;

public static partial class Platform
{
    public static partial class PlatformInterface
    {
        public static bool Create(Options options) => Native.CallStatic("Platform", "PlatformInterface", "create", options.Native).AsBool();

        public static Result Initialize(Options options) => (Result)Native.CallStatic("Platform", "PlatformInterface", "initialize", options.Native).AsInt64();

        public static void Release() => Native.CallStatic("Platform", "PlatformInterface", "release");

        public static Result Shutdown() => (Result)Native.CallStatic("Platform", "PlatformInterface", "shutdown").AsInt64();

        public static Data GetDesktopCrossplayStatusInfo() => new(Native.CallStatic("Platform", "PlatformInterface", "get_desktop_crossplay_status_info").AsGodotDictionary());
    }

    public static Options NewInitializeOptions() => new("Platform", "InitializeOptions");

    public static Options NewCreateOptions() => new("Platform", "CreateOptions");
}

public static partial class PlayerDataStorage
{
    public static partial class PlayerDataStorageInterface
    {
        public static FileTransferRequest ReadFile(Options options) => new(Native.CallStatic("PlayerDataStorage", "PlayerDataStorageInterface", "read_file", options.Native));

        public static FileTransferRequest WriteFile(Options options) => new(Native.CallStatic("PlayerDataStorage", "PlayerDataStorageInterface", "write_file", options.Native));
    }

    public static Options NewReadFileOptions() => new("PlayerDataStorage", "ReadFileOptions");

    public static Options NewWriteFileOptions() => new("PlayerDataStorage", "WriteFileOptions");
}

public static partial class AntiCheatClient
{
    public static partial class AntiCheatClientInterface
    {
        public static Data GetSystemRequirementStatus(AntiCheatCommonClientSystemConfig clientSystemConfig)
        {
            var options = new Options("AntiCheatClient", "GetSystemRequirementStatusOptions");
            options["client_system_config"] = (long)clientSystemConfig;
            return new Data(Native.CallStatic("AntiCheatClient", "AntiCheatClientInterface", "get_system_requirement_status", options.Native).AsGodotDictionary());
        }

        public static Data GetPersistentSetting(PersistentSetting setting)
        {
            var options = new Options("AntiCheatClient", "GetPersistentSettingOptions");
            options["setting"] = (long)setting;
            return new Data(Native.CallStatic("AntiCheatClient", "AntiCheatClientInterface", "get_persistent_setting", options.Native).AsGodotDictionary());
        }
    }
}

public static partial class TitleStorage
{
    public static partial class TitleStorageInterface
    {
        public static FileTransferRequest ReadFile(Options options) => new(Native.CallStatic("TitleStorage", "TitleStorageInterface", "read_file", options.Native));
    }

    public static Options NewReadFileOptions() => new("TitleStorage", "ReadFileOptions");
}

public static partial class RTCAudio
{
    public static partial class RTCAudioInterface
    {
        public static Request<Data> QueryInputDevicesInformation() =>
            new(Native.CallStatic("RTCAudio", "RTCAudioInterface", "query_input_devices_information"), result => new Data(result));

        public static Request<Data> QueryOutputDevicesInformation() =>
            new(Native.CallStatic("RTCAudio", "RTCAudioInterface", "query_output_devices_information"), result => new Data(result));
    }
}

public static partial class Lobby
{
    public static partial class LobbyInterface
    {
        public static Data GetRtcRoomName(string lobbyId, string? localUserId = null)
        {
            var options = new Options("Lobby", "GetRtcRoomNameOptions");
            options["lobby_id"] = lobbyId;
            options["local_user_id"] = localUserId ?? Runtime.LocalProductUserId;
            return new Data(Native.CallStatic("Lobby", "LobbyInterface", "get_rtc_room_name", options.Native).AsGodotDictionary());
        }
    }
}

public static partial class Logging
{
    public static Result SetLogLevel(LogCategory category, LogLevel level) => (Result)Native.IEOS.Call("logging_interface_set_log_level", (long)category, (long)level).AsInt64();
}

public static class Version
{
    public static string GetVersion() => Native.IEOS.Call("version_interface_get_version").AsString();

    public static GDictionary GetConstants() => Native.IEOS.Call("version_interface_get_constants").AsGodotDictionary();
}
