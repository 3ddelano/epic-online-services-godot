#include "godot_cpp/variant/packed_int32_array.hpp"
#include "ieos.h"

static Array eosg_rtc_audio_copy_input_devices(EOS_HRTCAudio handle) {
    EOS_RTCAudio_GetInputDevicesCountOptions count_options;
    memset(&count_options, 0, sizeof(count_options));
    count_options.ApiVersion = EOS_RTCAUDIO_GETINPUTDEVICESCOUNT_API_LATEST;
    uint32_t count = EOS_RTCAudio_GetInputDevicesCount(handle, &count_options);

    Array devices;
    for (uint32_t i = 0; i < count; i++) {
        EOS_RTCAudio_CopyInputDeviceInformationByIndexOptions copy_options;
        memset(&copy_options, 0, sizeof(copy_options));
        copy_options.ApiVersion = EOS_RTCAUDIO_COPYINPUTDEVICEINFORMATIONBYINDEX_API_LATEST;
        copy_options.DeviceIndex = i;
        EOS_RTCAudio_InputDeviceInformation *info = nullptr;
        if (EOS_RTCAudio_CopyInputDeviceInformationByIndex(handle, &copy_options, &info) == EOS_EResult::EOS_Success) {
            devices.append(eosg_rtc_audio_input_device_information_to_dict_and_release(info));
        }
    }
    return devices;
}

static Array eosg_rtc_audio_copy_output_devices(EOS_HRTCAudio handle) {
    EOS_RTCAudio_GetOutputDevicesCountOptions count_options;
    memset(&count_options, 0, sizeof(count_options));
    count_options.ApiVersion = EOS_RTCAUDIO_GETOUTPUTDEVICESCOUNT_API_LATEST;
    uint32_t count = EOS_RTCAudio_GetOutputDevicesCount(handle, &count_options);

    Array devices;
    for (uint32_t i = 0; i < count; i++) {
        EOS_RTCAudio_CopyOutputDeviceInformationByIndexOptions copy_options;
        memset(&copy_options, 0, sizeof(copy_options));
        copy_options.ApiVersion = EOS_RTCAUDIO_COPYOUTPUTDEVICEINFORMATIONBYINDEX_API_LATEST;
        copy_options.DeviceIndex = i;
        EOS_RTCAudio_OutputDeviceInformation *info = nullptr;
        if (EOS_RTCAudio_CopyOutputDeviceInformationByIndex(handle, &copy_options, &info) == EOS_EResult::EOS_Success) {
            devices.append(eosg_rtc_audio_output_device_information_to_dict_and_release(info));
        }
    }
    return devices;
}

int IEOS::rtc_audio_interface_send_audio(const Ref<RefCounted> &p_options) {
    ERR_FAIL_NULL_V(s_rtcAudioInterface, static_cast<int>(EOS_EResult::EOS_InvalidState));

    const CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    const CharString room_name = VARIANT_TO_CHARSTRING(p_options->get("room_name"));

    const int sample_rate = p_options->get("sample_rate");
    const int channels = p_options->get("channels");
    PackedInt32Array frames_array = p_options->get("frames");
    const int samples_count = frames_array.size();
    ERR_FAIL_COND_V_MSG(channels <= 0, static_cast<int>(EOS_EResult::EOS_InvalidParameters), "channels must be at least 1.");
    ERR_FAIL_COND_V_MSG(samples_count % channels != 0, static_cast<int>(EOS_EResult::EOS_InvalidParameters), "frames must hold the same number of samples for every channel.");

    LocalVector<int16_t> frames_data;
    frames_data.resize(samples_count);
    for (int i = 0; i < samples_count; i++) {
        frames_data[i] = static_cast<int16_t>(static_cast<int>(frames_array[i]));
    }

    EOS_RTCAudio_AudioBuffer audio_buffer;
    memset(&audio_buffer, 0, sizeof(audio_buffer));
    audio_buffer.ApiVersion = EOS_RTCAUDIO_AUDIOBUFFER_API_LATEST;
    audio_buffer.Frames = frames_data.ptr();
    audio_buffer.FramesCount = static_cast<uint32_t>(samples_count / channels);
    audio_buffer.SampleRate = static_cast<uint32_t>(sample_rate);
    audio_buffer.Channels = static_cast<uint32_t>(channels);

    EOS_RTCAudio_SendAudioOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_RTCAUDIO_SENDAUDIO_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.RoomName = room_name.get_data();
    options.Buffer = &audio_buffer;

    EOS_EResult result = EOS_RTCAudio_SendAudio(s_rtcAudioInterface, &options);

    return static_cast<int>(result);
}

Ref<EOSGRequest> IEOS::rtc_audio_interface_query_input_devices_information(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_rtcAudioInterface, EOSGRequest::failed(EOS_EResult::EOS_InvalidState));
    Ref<EOSGRequest> request;
    request.instantiate();
    EOS_RTCAudio_QueryInputDevicesInformationOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_RTCAUDIO_QUERYINPUTDEVICESINFORMATION_API_LATEST;

    EOS_RTCAudio_QueryInputDevicesInformation(s_rtcAudioInterface, &options, begin_request(p_options, request), [](const EOS_RTCAudio_OnQueryInputDevicesInformationCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<EOSGRequest> request = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode).request;
        ERR_FAIL_NULL(request);
        ret["input_devices"] = data->ResultCode == EOS_EResult::EOS_Success ? eosg_rtc_audio_copy_input_devices(IEOS::get_singleton()->s_rtcAudioInterface) : Array();
        request->complete(ret);
    });
    return request;
}

Ref<EOSGRequest> IEOS::rtc_audio_interface_query_output_devices_information(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_rtcAudioInterface, EOSGRequest::failed(EOS_EResult::EOS_InvalidState));
    Ref<EOSGRequest> request;
    request.instantiate();
    EOS_RTCAudio_QueryOutputDevicesInformationOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_RTCAUDIO_QUERYOUTPUTDEVICESINFORMATION_API_LATEST;

    EOS_RTCAudio_QueryOutputDevicesInformation(s_rtcAudioInterface, &options, begin_request(p_options, request), [](const EOS_RTCAudio_OnQueryOutputDevicesInformationCallbackInfo *data) {
        Dictionary ret;
        ret["result_code"] = static_cast<int>(data->ResultCode);
        Ref<EOSGRequest> request = IEOS::get_singleton()->finish_request(data->ClientData, data->ResultCode).request;
        ERR_FAIL_NULL(request);
        ret["output_devices"] = data->ResultCode == EOS_EResult::EOS_Success ? eosg_rtc_audio_copy_output_devices(IEOS::get_singleton()->s_rtcAudioInterface) : Array();
        request->complete(ret);
    });
    return request;
}

int IEOS::rtc_audio_interface_add_notify_audio_before_render(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_rtcAudioInterface, static_cast<int>(EOS_INVALID_NOTIFICATIONID));
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString room_name = VARIANT_TO_CHARSTRING(p_options->get("room_name"));
    bool unmixed_audio = p_options->get("unmixed_audio");

    EOS_RTCAudio_AddNotifyAudioBeforeRenderOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_RTCAUDIO_ADDNOTIFYAUDIOBEFORERENDER_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.RoomName = room_name.get_data();
    options.bUnmixedAudio = unmixed_audio ? EOS_TRUE : EOS_FALSE;

    EOS_NotificationId notification_id = EOS_RTCAudio_AddNotifyAudioBeforeRender(s_rtcAudioInterface, &options, (void *)*p_options, [](const EOS_RTCAudio_AudioBeforeRenderCallbackInfo *data) {
        Dictionary ret;
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["room_name"] = EOSG_GET_STRING(data->RoomName);
        ret["buffer"] = eosg_rtc_audio_audio_buffer_to_dict(data->Buffer);
        ret["participant_id"] = eosg_product_user_id_to_string(data->ParticipantId);
        IEOS::get_singleton()->emit_signal_deferred("rtc_audio_interface_audio_before_render", ret);
    });

    return static_cast<int>(notification_id);
}

int IEOS::rtc_audio_interface_add_notify_audio_before_send(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_rtcAudioInterface, static_cast<int>(EOS_INVALID_NOTIFICATIONID));
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString room_name = VARIANT_TO_CHARSTRING(p_options->get("room_name"));

    EOS_RTCAudio_AddNotifyAudioBeforeSendOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_RTCAUDIO_ADDNOTIFYAUDIOBEFORESEND_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.RoomName = room_name.get_data();

    EOS_NotificationId notification_id = EOS_RTCAudio_AddNotifyAudioBeforeSend(s_rtcAudioInterface, &options, (void *)*p_options, [](const EOS_RTCAudio_AudioBeforeSendCallbackInfo *data) {
        Dictionary ret;
        ret["local_user_id"] = eosg_product_user_id_to_string(data->LocalUserId);
        ret["room_name"] = EOSG_GET_STRING(data->RoomName);
        ret["buffer"] = eosg_rtc_audio_audio_buffer_to_dict(data->Buffer);
        IEOS::get_singleton()->emit_signal_deferred("rtc_audio_interface_audio_before_send", ret);
    });
    return static_cast<int>(notification_id);
}
