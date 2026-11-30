#include "eosg_lobby_details.h"
#include "godot_cpp/variant/utility_functions.hpp"
#include "ieos.h"
using namespace godot;

Dictionary IEOS::lobby_interface_get_rtc_room_name(Ref<RefCounted> p_options) {
    ERR_FAIL_NULL_V(s_lobbyInterface, {});
    CharString local_user_id = VARIANT_TO_CHARSTRING(p_options->get("local_user_id"));
    CharString lobby_id = VARIANT_TO_CHARSTRING(p_options->get("lobby_id"));

    EOS_Lobby_GetRTCRoomNameOptions options;
    memset(&options, 0, sizeof(options));
    options.ApiVersion = EOS_LOBBY_GETRTCROOMNAME_API_LATEST;
    options.LocalUserId = eosg_string_to_product_user_id(local_user_id.get_data());
    options.LobbyId = lobby_id.get_data();

    // EOS does not define a max RTC room name length; retry with the required size on EOS_LimitExceeded
    LocalVector<char> outBuffer;
    outBuffer.resize(256);
    uint32_t outBufferSize = outBuffer.size();
    EOS_EResult res = EOS_Lobby_GetRTCRoomName(s_lobbyInterface, &options, outBuffer.ptr(), &outBufferSize);
    if (res == EOS_EResult::EOS_LimitExceeded) {
        outBuffer.resize(outBufferSize);
        res = EOS_Lobby_GetRTCRoomName(s_lobbyInterface, &options, outBuffer.ptr(), &outBufferSize);
    }

    Dictionary ret;
    ret["result_code"] = static_cast<int>(res);
    ret["rtc_room_name"] = res == EOS_EResult::EOS_Success ? String::utf8(outBuffer.ptr()) : String("");

    return ret;
}
