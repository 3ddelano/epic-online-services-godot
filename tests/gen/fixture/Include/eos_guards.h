#pragma once
#include "eos_widgets.h"

#define EOS_GUARDS_REGISTERCLIENT_API_LATEST 1
#define EOS_GUARDS_UNREGISTERCLIENT_API_LATEST 1
#define EOS_GUARDS_PROTECTMESSAGE_API_LATEST 1
#define EOS_GUARDS_ADDNOTIFYMESSAGETOCLIENT_API_LATEST 1
#define EOS_GUARDS_ISWATCHING_API_LATEST 1
#define EOS_GUARDS_LOADCATALOG_API_LATEST 1
#define EOS_GUARDS_APPLYPASS_API_LATEST 1
#define EOS_GUARDS_SCAN_API_LATEST 1
#define EOS_GUARDS_SCANSETTINGS_API_LATEST 1
#define EOS_GUARDS_LABEL_API_LATEST 1
#define EOS_GUARDS_QUERYRULES_API_LATEST 1
#define EOS_GUARDS_COPYPASSBYINDEX_API_LATEST 1
#define EOS_GUARDS_GETPASSCOUNT_API_LATEST 1
#define EOS_GUARDS_COPYRECORD_API_LATEST 1
#define EOS_GUARDS_RECORD_API_LATEST 1
#define EOS_GUARDPASS_GETLEVEL_API_LATEST 1
#define EOS_GUARDPASS_SETTAGS_API_LATEST 1
#define EOS_GUARDPASS_TAG_API_LATEST 1

typedef struct EOS_GuardsHandle *EOS_HGuards;
typedef struct EOS_GuardPassHandle *EOS_HGuardPass;
typedef void *EOS_AntiCheatCommon_ClientHandle;
typedef struct EOS_ContinuanceTokenDetails *EOS_ContinuanceToken;

EOS_STRUCT(EOS_AntiCheatCommon_Vec3f, (float x; float y; float z;));

EOS_STRUCT(EOS_AntiCheatCommon_Quat, (float w; float x; float y; float z;));

EOS_ENUM(EOS_EGuardIdType,
        EOS_GIT_Epic = 0,
        EOS_GIT_External = 1);

EOS_STRUCT(EOS_Guards_RegisterClientOptions, (int32_t ApiVersion; EOS_AntiCheatCommon_ClientHandle ClientHandle; EOS_ProductUserId UserId; EOS_EpicAccountId AccountId; const char *IpAddress; float Weight; int64_t Score; uint64_t Stamp; uint16_t Port; uint8_t Level; EOS_EResult LastResult; EOS_AntiCheatCommon_Vec3f * Position; EOS_AntiCheatCommon_Quat * Rotation;));

EOS_STRUCT(EOS_Guards_UnregisterClientOptions, (int32_t ApiVersion; EOS_AntiCheatCommon_ClientHandle ClientHandle;));

EOS_STRUCT(EOS_Guards_ProtectMessageOptions, (int32_t ApiVersion; EOS_AntiCheatCommon_ClientHandle ClientHandle; uint32_t DataLengthBytes; const void *Data; uint32_t OutBufferSizeBytes;));

EOS_STRUCT(EOS_Guards_AddNotifyMessageToClientOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Guards_MessageToClientCallbackInfo, (void *ClientData; EOS_AntiCheatCommon_ClientHandle ClientHandle; uint8_t Channel; const void *MessageData; uint32_t MessageDataSizeBytes;));

EOS_DECLARE_CALLBACK(EOS_Guards_OnMessageToClientCallback, const EOS_Guards_MessageToClientCallbackInfo *Data);

EOS_STRUCT(EOS_Guards_IsWatchingOptions, (int32_t ApiVersion; EOS_AntiCheatCommon_ClientHandle ClientHandle;));

EOS_STRUCT(EOS_Guards_LoadCatalogOptions, (int32_t ApiVersion; const char *PathToBinFile;));

EOS_STRUCT(EOS_Guards_ApplyPassOptions, (int32_t ApiVersion; EOS_HGuardPass PassHandle;));

EOS_STRUCT(EOS_Guards_ScanSettings, (int32_t ApiVersion; uint32_t Depth; EOS_Bool bDeep;));

EOS_STRUCT(EOS_Guards_Label, (int32_t ApiVersion; const char *Name;));

EOS_STRUCT(EOS_Guards_ScanOptions, (
                                           int32_t ApiVersion; EOS_ProductUserId LocalUserId; const EOS_Guards_ScanSettings *Settings; const char **Tags; uint32_t TagsCount; const uint32_t *Ports; uint32_t PortsCount; const EOS_Guards_Label *Labels; uint32_t LabelsCount; const char **Keys; uint32_t KeysCount; const char **Values; union {
                                               int64_t AsInt64;
                                               const char *AsUtf8;
                                           } Value;
                                           EOS_EAttributeType ValueType; union {
                                               EOS_EpicAccountId Epic;
                                               const char *External;
                                           } Id;
                                           EOS_EGuardIdType IdType;));

EOS_STRUCT(EOS_Guards_RecordEntry, (int32_t ApiVersion; const char *Name; int32_t Count;));

EOS_STRUCT(EOS_Guards_QueryRulesOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; const EOS_Guards_ScanSettings *Settings;));

EOS_STRUCT(EOS_Guards_QueryRulesCallbackInfo, (EOS_EResult ResultCode; void *ClientData; EOS_ProductUserId LocalUserId; const EOS_Guards_ScanSettings *Settings; uint8_t Version; EOS_ContinuanceToken ContinuanceToken; EOS_Bool bComplete; EOS_EpicAccountId AccountId; float Weight; int64_t Total; uint64_t Stamp; EOS_EResult PreviousResult; const EOS_ProductUserId *Members; uint32_t MembersCount; const EOS_Guards_RecordEntry *Entries; uint32_t EntriesCount;));

EOS_DECLARE_CALLBACK(EOS_Guards_OnQueryRulesCallback, const EOS_Guards_QueryRulesCallbackInfo *Data);

EOS_STRUCT(EOS_Guards_GetPassCountOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId;));

EOS_STRUCT(EOS_Guards_CopyPassByIndexOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; uint32_t PassIndex;));

EOS_STRUCT(EOS_Guards_Record, (int32_t ApiVersion; double Ratio; EOS_EpicAccountId AccountId; int32_t Delta; int64_t Total; EOS_EResult Outcome; uint64_t Stamp; uint8_t Level; const EOS_Guards_RecordEntry *Entries; uint32_t EntriesCount;));

EOS_STRUCT(EOS_Guards_CopyRecordOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId;));

EOS_STRUCT(EOS_GuardPass_GetLevelOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_GuardPass_Tag, (int32_t ApiVersion; const char *Name;));

EOS_STRUCT(EOS_GuardPass_SetTagsOptions, (int32_t ApiVersion; const EOS_GuardPass_Tag *Tags; uint32_t TagsCount;));

EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_RegisterClient(EOS_HGuards Handle, const EOS_Guards_RegisterClientOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_UnregisterClient(EOS_HGuards Handle, const EOS_Guards_UnregisterClientOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_ProtectMessage(EOS_HGuards Handle, const EOS_Guards_ProtectMessageOptions *Options, void *OutBuffer, uint32_t *OutBytesWritten);
EOS_DECLARE_FUNC(EOS_NotificationId)
EOS_Guards_AddNotifyMessageToClient(EOS_HGuards Handle, const EOS_Guards_AddNotifyMessageToClientOptions *Options, void *ClientData, EOS_Guards_OnMessageToClientCallback NotificationFn);
EOS_DECLARE_FUNC(void)
EOS_Guards_RemoveNotifyMessageToClient(EOS_HGuards Handle, EOS_NotificationId NotificationId);
EOS_DECLARE_FUNC(EOS_Bool)
EOS_Guards_IsWatching(EOS_HGuards Handle, const EOS_Guards_IsWatchingOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_GetSelectedAccountId(EOS_HGuards Handle, const EOS_EpicAccountId LocalUserId, EOS_EpicAccountId *OutSelectedAccountId);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_LoadCatalog(EOS_HGuards Handle, const EOS_Guards_LoadCatalogOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_ApplyPass(EOS_HGuards Handle, const EOS_Guards_ApplyPassOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_Scan(EOS_HGuards Handle, const EOS_Guards_ScanOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_QueryRules(EOS_HGuards Handle, const EOS_Guards_QueryRulesOptions *Options, void *ClientData, const EOS_Guards_OnQueryRulesCallback CompletionDelegate);
EOS_DECLARE_FUNC(uint32_t)
EOS_Guards_GetPassCount(EOS_HGuards Handle, const EOS_Guards_GetPassCountOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_CopyPassByIndex(EOS_HGuards Handle, const EOS_Guards_CopyPassByIndexOptions *Options, EOS_HGuardPass *OutPass);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Guards_CopyRecord(EOS_HGuards Handle, const EOS_Guards_CopyRecordOptions *Options, EOS_Guards_Record **OutRecord);
EOS_DECLARE_FUNC(void)
EOS_Guards_Record_Release(EOS_Guards_Record *Record);
EOS_DECLARE_FUNC(uint32_t)
EOS_GuardPass_GetLevel(EOS_HGuardPass Handle, const EOS_GuardPass_GetLevelOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_GuardPass_SetTags(EOS_HGuardPass Handle, const EOS_GuardPass_SetTagsOptions *Options);
EOS_DECLARE_FUNC(void)
EOS_GuardPass_Release(EOS_HGuardPass Handle);
