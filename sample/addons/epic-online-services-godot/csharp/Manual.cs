#nullable enable
using System;
using Godot;

namespace EOSG;

public static partial class Platform
{
    public sealed class InitializeOptions : Options
    {
        public InitializeOptions() : base("Platform", "InitializeOptions") { }
        internal InitializeOptions(GodotObject native) : base(native) { }
        public string ProductName { get => GetString("product_name"); set => Set("product_name", value); }
        public string ProductVersion { get => GetString("product_version"); set => Set("product_version", value); }
        public string AndroidInternalDirectory { get => GetString("android_internal_directory"); set => Set("android_internal_directory", value); }
        public string AndroidExternalDirectory { get => GetString("android_external_directory"); set => Set("android_external_directory", value); }
    }

    public sealed class RtcOptions : Options
    {
        public RtcOptions() : base("Platform", "RTCOptions") { }
        internal RtcOptions(GodotObject native) : base(native) { }
        public RtcBackgroundMode? BackgroundMode
        {
            get => Has("background_mode") ? GetEnum<RtcBackgroundMode>("background_mode") : null;
            set => Set("background_mode", value is { } mode ? Variant.From((long)mode) : default);
        }
    }

    public sealed class CreateOptions : Options
    {
        public CreateOptions() : base("Platform", "CreateOptions") { }
        internal CreateOptions(GodotObject native) : base(native) { }
        public string ClientId { get => GetString("client_id"); set => Set("client_id", value); }
        public string ClientSecret { get => GetString("client_secret"); set => Set("client_secret", value); }
        public string DeploymentId { get => GetString("deployment_id"); set => Set("deployment_id", value); }
        public string EncryptionKey { get => GetString("encryption_key"); set => Set("encryption_key", value); }
        public string ProductId { get => GetString("product_id"); set => Set("product_id", value); }
        public string SandboxId { get => GetString("sandbox_id"); set => Set("sandbox_id", value); }
        public string CacheDirectory { get => GetString("cache_directory"); set => Set("cache_directory", value); }
        public PlatformFlags Flags { get => GetEnum<PlatformFlags>("flags"); set => SetEnum("flags", value); }
        public bool IsServer { get => GetBool("is_server"); set => Set("is_server", value); }
        public string OverrideCountryCode { get => GetString("override_country_code"); set => Set("override_country_code", value); }
        public string OverrideLocaleCode { get => GetString("override_locale_code"); set => Set("override_locale_code", value); }
        public long TickBudgetInMilliseconds { get => GetLong("tick_budget_in_milliseconds"); set => Set("tick_budget_in_milliseconds", value); }
        public double? TaskNetworkTimeoutSeconds
        {
            get => Has("task_network_timeout_seconds") ? GetDouble("task_network_timeout_seconds") : null;
            set => Set("task_network_timeout_seconds", value is { } seconds ? Variant.From(seconds) : default);
        }
        public RtcOptions? RtcOptions { get => GetObject("rtc_options", o => new RtcOptions(o)); set => SetObject("rtc_options", value); }
    }

    public static partial class PlatformInterface
    {
        public static bool Create(CreateOptions options) => Native.CallStatic("Platform", "PlatformInterface", "create", options.Native).AsBool();

        public static Result Initialize(InitializeOptions options) => (Result)Native.CallStatic("Platform", "PlatformInterface", "initialize", options.Native).AsInt64();

        public static void Release() => Native.CallStatic("Platform", "PlatformInterface", "release");

        public static Result Shutdown() => (Result)Native.CallStatic("Platform", "PlatformInterface", "shutdown").AsInt64();

        public static bool IsInitialized() => Native.CallStatic("Platform", "PlatformInterface", "is_initialized").AsBool();

        public static bool IsCreated() => Native.CallStatic("Platform", "PlatformInterface", "is_created").AsBool();

        public static Godot.Collections.Dictionary<string, long> GetNotificationIds() => Native.CallStatic("Platform", "PlatformInterface", "get_notification_ids").AsGodotDictionary<string, long>();
        public static Godot.Collections.Dictionary<string, bool> GetInterfaceAvailability() => Native.CallStatic("Platform", "PlatformInterface", "get_interface_availability").AsGodotDictionary<string, bool>();
    }

    [Obsolete("Use new Platform.InitializeOptions() instead.")]
    public static InitializeOptions NewInitializeOptions() => new();

    [Obsolete("Use new Platform.CreateOptions() instead.")]
    public static CreateOptions NewCreateOptions() => new();
}

public static partial class AntiCheatClient
{
    public static partial class AntiCheatClientInterface
    {
        public static GetSystemRequirementStatusResult GetSystemRequirementStatus(AntiCheatCommonClientSystemConfig clientSystemConfig) =>
            GetSystemRequirementStatus(new GetSystemRequirementStatusOptions { ClientSystemConfig = clientSystemConfig });

        public static GetPersistentSettingResult GetPersistentSetting(AntiCheatClientPersistentSetting setting) =>
            GetPersistentSetting(new GetPersistentSettingOptions { Setting = setting });
    }
}

public static partial class Lobby
{
    public static partial class LobbyInterface
    {
        public static GetRtcRoomNameResult GetRtcRoomName(string lobbyId, string? localUserId = null) =>
            GetRtcRoomName(new GetRtcRoomNameOptions { LobbyId = lobbyId, LocalUserId = localUserId ?? Runtime.LocalProductUserId });
    }
}
