#include "eos_leaderboards.h"
#include "eos_sdk.h"
#include "eos_sessions.h"
#include <cstdio>
#include <cstdlib>

static EOS_Sessions_OnUpdateSessionCallback callback;
static void *client_data;
static int tick_index;
static EOS_Leaderboards_OnQueryLeaderboardRanksCompleteCallback ranks_callback;
static void *ranks_client_data;
static int ranks_tick_index;
static int platform_token, sessions_token, modification_token, leaderboards_token;

static EOS_EResult next_result(int &index) {
    const int retries = std::atoi(std::getenv("EOSG_TEST_RETRIES"));
    if (index++ < retries) {
        return EOS_EResult::EOS_OperationWillRetry;
    }
    return static_cast<EOS_EResult>(std::atoi(std::getenv("EOSG_TEST_RESULT")));
}

EOS_HPlatform EOS_CALL EOS_Platform_Create(const EOS_Platform_Options *) {
    return reinterpret_cast<EOS_HPlatform>(&platform_token);
}
EOS_HSessions EOS_CALL EOS_Platform_GetSessionsInterface(EOS_HPlatform) {
    return reinterpret_cast<EOS_HSessions>(&sessions_token);
}
EOS_HLeaderboards EOS_CALL EOS_Platform_GetLeaderboardsInterface(EOS_HPlatform) {
    return reinterpret_cast<EOS_HLeaderboards>(&leaderboards_token);
}
void EOS_CALL EOS_Leaderboards_QueryLeaderboardRanks(EOS_HLeaderboards,
        const EOS_Leaderboards_QueryLeaderboardRanksOptions *, void *data,
        EOS_Leaderboards_OnQueryLeaderboardRanksCompleteCallback completion) {
    ranks_client_data = data;
    ranks_callback = completion;
    ranks_tick_index = 0;
}
EOS_EResult EOS_CALL EOS_Sessions_CreateSessionModification(EOS_HSessions,
        const EOS_Sessions_CreateSessionModificationOptions *, EOS_HSessionModification *out) {
    *out = reinterpret_cast<EOS_HSessionModification>(&modification_token);
    return EOS_EResult::EOS_Success;
}
void EOS_CALL EOS_Sessions_UpdateSession(EOS_HSessions,
        const EOS_Sessions_UpdateSessionOptions *, void *data,
        EOS_Sessions_OnUpdateSessionCallback completion) {
    client_data = data;
    callback = completion;
    tick_index = 0;
}
static void tick_ranks() {
    if (!ranks_callback) {
        return;
    }
    const EOS_EResult result = next_result(ranks_tick_index);
    EOS_Leaderboards_OnQueryLeaderboardRanksCompleteCallbackInfo info{};
    info.ResultCode = result;
    info.ClientData = ranks_client_data;
    info.LeaderboardId = "Board";
    std::printf("SDK double: ranks callback %d result=%d\n", ranks_tick_index, static_cast<int>(result));
    std::fflush(stdout);
    const auto invoke = ranks_callback;
    if (EOS_EResult_IsOperationComplete(result)) {
        ranks_callback = nullptr;
    }
    invoke(&info);
}
static void tick_session() {
    if (!callback) {
        return;
    }
    const EOS_EResult result = next_result(tick_index);
    const bool complete = EOS_EResult_IsOperationComplete(result);
    EOS_Sessions_UpdateSessionCallbackInfo info{};
    info.ResultCode = result;
    info.ClientData = client_data;
    info.SessionName = "Issue31";
    info.SessionId = result == EOS_EResult::EOS_Success ? "test-session-id" : nullptr;
    std::printf("SDK double: callback %d result=%d\n", tick_index, static_cast<int>(result));
    std::fflush(stdout);
    const auto invoke = callback;
    if (complete) {
        callback = nullptr;
    }
    invoke(&info);
}
void EOS_CALL EOS_Platform_Release(EOS_HPlatform) {
    if (!ranks_callback) {
        return;
    }
    EOS_Leaderboards_OnQueryLeaderboardRanksCompleteCallbackInfo info{};
    info.ResultCode = EOS_EResult::EOS_Canceled;
    info.ClientData = ranks_client_data;
    info.LeaderboardId = "Board";
    std::printf("SDK double: ranks callback on release result=%d\n", static_cast<int>(info.ResultCode));
    std::fflush(stdout);
    const auto invoke = ranks_callback;
    ranks_callback = nullptr;
    invoke(&info);
}
void EOS_CALL EOS_Platform_Tick(EOS_HPlatform) {
    tick_session();
    tick_ranks();
}
