#include "eosg_packet_peer_mediator.h"
#include "ieos.h"
#ifdef __ANDROID__
#include "Android/eos_android.h"
#endif
using namespace godot;

bool IEOS::platform_interface_create(Ref<RefCounted> p_options) {
    ERR_FAIL_COND_V_MSG(s_platformInterface != nullptr, false, "An EOS platform already exists. Release it before creating another.");
    CharString productId = VARIANT_TO_CHARSTRING(p_options->get("product_id"));
    CharString sandboxId = VARIANT_TO_CHARSTRING(p_options->get("sandbox_id"));
    CharString deploymentId = VARIANT_TO_CHARSTRING(p_options->get("deployment_id"));
    CharString encryptionKey = VARIANT_TO_CHARSTRING(p_options->get("encryption_key"));
    int64_t flags = p_options->get("flags");
    int tickBudgetInMilliseconds = p_options->get("tick_budget_in_milliseconds");
    Variant taskNetworkTimeoutSeconds = p_options->get("task_network_timeout_seconds");
    CharString clientId = VARIANT_TO_CHARSTRING(p_options->get("client_id"));
    CharString clientSecret = VARIANT_TO_CHARSTRING(p_options->get("client_secret"));
    CharString overrideCountryCode = VARIANT_TO_CHARSTRING(p_options->get("override_country_code"));
    CharString overrideLocaleCode = VARIANT_TO_CHARSTRING(p_options->get("override_locale_code"));
    CharString cache_directory = VARIANT_TO_CHARSTRING(p_options->get("cache_directory"));

    EOS_Platform_Options platformOptions;
    memset(&platformOptions, 0, sizeof(platformOptions));
    platformOptions.ApiVersion = EOS_PLATFORM_OPTIONS_API_LATEST;
    platformOptions.ProductId = productId.get_data();
    platformOptions.SandboxId = sandboxId.get_data();

    if (clientId.length() != 0) {
        platformOptions.ClientCredentials.ClientId = clientId.get_data();
    }
    if (clientSecret.length() != 0) {
        platformOptions.ClientCredentials.ClientSecret = clientSecret.get_data();
    }
    platformOptions.bIsServer = VARIANT_TO_EOS_BOOL(p_options->get("is_server"));
    if (encryptionKey.length() != 0) {
        platformOptions.EncryptionKey = encryptionKey.get_data();
    }
    if (overrideCountryCode.length() != 0) {
        platformOptions.OverrideCountryCode = overrideCountryCode.get_data();
    }
    if (overrideLocaleCode.length() != 0) {
        platformOptions.OverrideLocaleCode = overrideLocaleCode.get_data();
    }
    if (cache_directory.length() != 0) {
        platformOptions.CacheDirectory = cache_directory.get_data();
    }
    platformOptions.DeploymentId = deploymentId.get_data();
    platformOptions.Flags = static_cast<uint64_t>(flags);
    platformOptions.TickBudgetInMilliseconds = tickBudgetInMilliseconds;

    EOS_Platform_RTCOptions rtcOptions;
    memset(&rtcOptions, 0, sizeof(rtcOptions));
    rtcOptions.ApiVersion = EOS_PLATFORM_RTCOPTIONS_API_LATEST;
#ifdef _WIN32
    EOS_Windows_RTCOptions windowsRTCOptions;
    memset(&windowsRTCOptions, 0, sizeof(windowsRTCOptions));
    windowsRTCOptions.ApiVersion = EOS_WINDOWS_RTCOPTIONS_API_LATEST;
    CharString xAudio29DllPath;
#endif
    Ref<RefCounted> p_rtc_options = p_options->get("rtc_options");
    if (p_rtc_options.is_valid()) {
#ifdef _WIN32
        if (OS::get_singleton()->has_feature("editor")) {
            xAudio29DllPath = ProjectSettings::get_singleton()->globalize_path("res://addons/epic-online-services-godot/bin/windows/x64/xaudio2_9redist.dll").utf8();
        } else {
            xAudio29DllPath = OS::get_singleton()->get_executable_path().get_base_dir().path_join("xaudio2_9redist.dll").utf8();
        }
        windowsRTCOptions.XAudio29DllPath = xAudio29DllPath.get_data();
        rtcOptions.PlatformSpecificOptions = &windowsRTCOptions;
#endif
        if (p_rtc_options->get("background_mode").get_type() != Variant::NIL) {
            int backgroundMode = p_rtc_options->get("background_mode");
            rtcOptions.BackgroundMode = static_cast<EOS_ERTCBackgroundMode>(backgroundMode);
        }
        platformOptions.RTCOptions = &rtcOptions;
    }

    double p_taskNetworkTimeoutSeconds = taskNetworkTimeoutSeconds;
    if (taskNetworkTimeoutSeconds.get_type() != Variant::NIL) {
        platformOptions.TaskNetworkTimeoutSeconds = &p_taskNetworkTimeoutSeconds;
    }

    if (!platformOptions.IntegratedPlatformOptionsContainerHandle) {
        EOS_IntegratedPlatform_CreateIntegratedPlatformOptionsContainerOptions createIntegratedPlatformOptionsContainerOptions{};
        createIntegratedPlatformOptionsContainerOptions.ApiVersion = EOS_INTEGRATEDPLATFORM_CREATEINTEGRATEDPLATFORMOPTIONSCONTAINER_API_LATEST;

        EOS_EResult createIntegratedPlatformOptionsContainerResult = EOS_IntegratedPlatform_CreateIntegratedPlatformOptionsContainer(&createIntegratedPlatformOptionsContainerOptions, &platformOptions.IntegratedPlatformOptionsContainerHandle);
        if (createIntegratedPlatformOptionsContainerResult != EOS_EResult::EOS_Success) {
            UtilityFunctions::printerr("\n[EOSG] Failed to create integrated platform options container:" + String(EOS_EResult_ToString(createIntegratedPlatformOptionsContainerResult)));
        }
    }

    s_platformInterface = EOS_Platform_Create(&platformOptions);

    if (platformOptions.IntegratedPlatformOptionsContainerHandle) {
        EOS_IntegratedPlatformOptionsContainer_Release(platformOptions.IntegratedPlatformOptionsContainerHandle);
    }

    if (s_platformInterface == nullptr) {
        isEOSPlatformCreated = false;
        return false;
    } else {
        isEOSPlatformCreated = true;
        platformGeneration++;
    }
    detach_requests_on_tree_exit();

    _acquire_interfaces();

    return true;
}

int IEOS::platform_interface_initialize(Ref<RefCounted> p_options) {
    CharString productName = VARIANT_TO_CHARSTRING(p_options->get("product_name"));
    CharString productVersion = VARIANT_TO_CHARSTRING(p_options->get("product_version"));

    EOS_InitializeOptions initOptions;
    memset(&initOptions, 0, sizeof(initOptions));
    initOptions.ApiVersion = EOS_INITIALIZE_API_LATEST;
    initOptions.ProductName = productName.get_data();
    initOptions.ProductVersion = productVersion.get_data();
    initOptions.AllocateMemoryFunction = nullptr;
    initOptions.ReallocateMemoryFunction = nullptr;
    initOptions.ReleaseMemoryFunction = nullptr;
    initOptions.Reserved = nullptr;
    initOptions.SystemInitializeOptions = nullptr;
    initOptions.OverrideThreadAffinity = nullptr;

#ifdef __ANDROID__
    CharString androidInternalDirectory = VARIANT_TO_CHARSTRING(p_options->get("android_internal_directory"));
    CharString androidExternalDirectory = VARIANT_TO_CHARSTRING(p_options->get("android_external_directory"));

    EOS_Android_InitializeOptions androidInitOptions;
    memset(&androidInitOptions, 0, sizeof(androidInitOptions));
    androidInitOptions.ApiVersion = EOS_ANDROID_INITIALIZEOPTIONS_API_LATEST;
    androidInitOptions.Reserved = nullptr;
    androidInitOptions.OptionalInternalDirectory = androidInternalDirectory.length() > 0 ? androidInternalDirectory.get_data() : nullptr;
    androidInitOptions.OptionalExternalDirectory = androidExternalDirectory.length() > 0 ? androidExternalDirectory.get_data() : nullptr;
    initOptions.SystemInitializeOptions = &androidInitOptions;
#endif

    EOS_EResult res = EOS_Initialize(&initOptions);
    if (res == EOS_EResult::EOS_Success) {
        isEOSInitialized = true;
    }

    EOS_EResult setCallbackResult = EOS_Logging_SetCallback([](const EOS_LogMessage *logMessage) {
        if (IEOS::get_singleton() == nullptr || !IEOS::get_singleton()->isEOSInitialized) {
            return;
        }
        Dictionary logMsg;
        logMsg["category"] = logMessage->Category;
        logMsg["message"] = logMessage->Message;
        logMsg["level"] = (int)logMessage->Level;
        IEOS::get_singleton()->emit_signal("logging_interface_log_message", logMsg);
    });

    if (setCallbackResult != EOS_EResult::EOS_Success) {
        UtilityFunctions::print("[EOSG] Failed to set logging callback: " + String(EOS_EResult_ToString(setCallbackResult)));
    }

    return static_cast<int>(res);
}

Dictionary IEOS::platform_interface_get_desktop_crossplay_status_info() {
    ERR_FAIL_NULL_V(s_platformInterface, eosg_invalid_state_result());
    EOS_Platform_GetDesktopCrossplayStatusOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_PLATFORM_GETDESKTOPCROSSPLAYSTATUS_API_LATEST;
    EOS_Platform_DesktopCrossplayStatusInfo outDesktopCrossplayStatusInfo;
    EOS_EResult result = EOS_Platform_GetDesktopCrossplayStatus(s_platformInterface, &options, &outDesktopCrossplayStatusInfo);

    Dictionary dict;
    dict["result_code"] = static_cast<int>(result);
    Dictionary desktopCrossplayStatus = Dictionary();
    if (result == EOS_EResult::EOS_Success) {
        desktopCrossplayStatus["status"] = static_cast<int>(outDesktopCrossplayStatusInfo.Status);
        desktopCrossplayStatus["service_init_result"] = static_cast<int>(outDesktopCrossplayStatusInfo.ServiceInitResult);
    }
    dict["desktop_crossplay_status"] = desktopCrossplayStatus;
    return dict;
}

void IEOS::_keep_platform_notification(const String &p_signal, int p_notification_id) {
    if (p_notification_id != static_cast<int>(EOS_INVALID_NOTIFICATIONID)) {
        platform_notification_ids[p_signal] = p_notification_id;
    }
}

Dictionary IEOS::platform_interface_get_notification_ids() {
    return platform_notification_ids.duplicate();
}

void IEOS::platform_interface_release() {
    if (EOSGPacketPeerMediator::get_singleton() != nullptr) {
        EOSGPacketPeerMediator::get_singleton()->terminate();
    }
    isEOSPlatformCreated = false;

    _release_interfaces();
    platform_notification_ids.clear();

    if (s_platformInterface != nullptr) {
        EOS_Platform_Release(s_platformInterface);
        s_platformInterface = nullptr;
    }
    drop_requests();
}

int IEOS::platform_interface_shutdown() {
    if (s_platformInterface != nullptr) {
        platform_interface_release();
    }
    isEOSInitialized = false;
    EOS_EResult res = EOS_Shutdown();
    return static_cast<int>(res);
}
