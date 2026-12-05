#pragma once
#include "eos_base.h"

#define EOS_WIDGETS_COUNTWIDGETS_API_LATEST 1
#define EOS_WIDGETS_GETSECRET_API_LATEST 1
#define EOS_WIDGETS_SECRET_BYTES 16
#define EOS_WIDGETS_COPYWIDGETBYINDEX_API_LATEST 2
#define EOS_WIDGETS_CREATEWIDGET_API_LATEST 1
#define EOS_WIDGETS_ATTRIBUTEDATA_API_LATEST 1
#define EOS_WIDGETS_ADDNOTIFYWIDGETCHANGED_API_LATEST 1
#define EOS_WIDGETS_GETWIDGETNAME_API_LATEST 1
#define EOS_WIDGETS_COPYWIDGETDETAILSHANDLE_API_LATEST 1
#define EOS_WIDGETS_OLDTHING_API_LATEST 1
#define EOS_WIDGETS_ADDNOTIFYWIDGETDELETED_API_LATEST 1
#define EOS_WIDGETS_WIDGETNAME_MAX_LENGTH 32
#define EOS_WIDGETS_GETROOMNAME_API_LATEST 1
#define EOS_WIDGETS_READWIDGET_API_LATEST 1
#define EOS_WIDGETS_WRITEWIDGET_API_LATEST 1
#define EOS_WIDGETDETAILS_GETPARTCOUNT_API_LATEST 1
#define EOS_WIDGETDETAILS_SETLABEL_API_LATEST 1
#define EOS_WIDGETDETAILS_ADDPARTS_API_LATEST 1
#define EOS_WIDGETDETAILS_PART_API_LATEST 1
#define EOS_WIDGETDETAILS_SETATTRIBUTE_API_LATEST 1
#define EOS_WIDGETS_SOUNDBUFFER_API_LATEST 1
#define EOS_WIDGETS_PLAYSOUND_API_LATEST 1
#define EOS_WIDGETS_SOUNDDEVICE_API_LATEST 1
#define EOS_WIDGETS_ADDNOTIFYSOUNDBEFOREPLAY_API_LATEST 1
#define EOS_WIDGETS_QUERYPORTS_API_LATEST 1
#define EOS_WIDGETS_GETPORTSCOUNT_API_LATEST 1
#define EOS_WIDGETS_COPYPORTBYINDEX_API_LATEST 1
#define EOS_WIDGETS_GETWIDGETSTATUS_API_LATEST 1
#define EOS_WIDGETS_GETSETTING_API_LATEST 1
#define EOS_WIDGETS_SETTING_MAX_VALUE_LENGTH 64
#define EOS_WIDGETS_GETTAGSCOUNT_API_LATEST 1
#define EOS_WIDGETS_GETTAGBYINDEX_API_LATEST 1
#define EOS_WIDGETS_TAG_MAX_LENGTH 24
#define EOS_WIDGETDETAILS_GETPARTOWNERBYINDEX_API_LATEST 1
#define EOS_WIDGETS_FILENAME_MAX_LENGTH_BYTES 64

typedef struct EOS_PlatformHandle *EOS_HPlatform;
typedef struct EOS_WidgetsHandle *EOS_HWidgets;
typedef struct EOS_WidgetDetailsHandle *EOS_HWidgetDetails;
typedef struct EOS_WidgetTransferHandle *EOS_HWidgetTransfer;
typedef const char *EOS_WidgetId;

EOS_ENUM(EOS_EAttributeType,
        EOS_AT_BOOLEAN = 0,
        EOS_AT_INT64 = 1,
        EOS_AT_DOUBLE = 2,
        EOS_AT_STRING = 3);

typedef EOS_EAttributeType EOS_EWidgetAttributeType;

/** The shape of a widget. */
EOS_ENUM(EOS_EWidgetShape,
        /** A square widget. */
        EOS_WS_Square = 0,
        EOS_WS_Round,
        EOS_WS_Star = (1 << 4));

EOS_STRUCT(EOS_Widgets_GetWidgetCountOptions, (
                                                      /** API Version: Set this to EOS_WIDGETS_COUNTWIDGETS_API_LATEST. */
                                                      int32_t ApiVersion; EOS_ProductUserId LocalUserId;));

EOS_STRUCT(EOS_Widgets_GetSecretOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_Settings, (int32_t ApiVersion; EOS_EWidgetShape Shape; EOS_Bool bVisible; const uint32_t *AllowedPlatformIds; uint32_t AllowedPlatformIdsCount;));

EOS_STRUCT(EOS_Widgets_Widget, (int32_t ApiVersion; EOS_WidgetId WidgetId; EOS_ProductUserId OwnerId; uint32_t Size; const char **Tags; uint32_t TagsCount; const EOS_Widgets_Settings *Settings; union {
    int64_t AsInt64;
    double AsDouble;
    EOS_Bool AsBool;
    const char *AsUtf8;
} Value;
                                       EOS_EWidgetAttributeType ValueType;));

EOS_STRUCT(EOS_Widgets_CopyWidgetByIndexOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; uint32_t WidgetIndex;));

EOS_STRUCT(EOS_Widgets_AttributeData, (int32_t ApiVersion; const char *Key; union {
    int64_t AsInt64;
    double AsDouble;
    EOS_Bool AsBool;
    const char *AsUtf8;
} Value;
                                              EOS_EWidgetAttributeType ValueType;));

EOS_STRUCT(EOS_Widgets_CreateWidgetOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; const char *Name; EOS_EWidgetShape Shape; const EOS_Widgets_AttributeData *Attribute; const EOS_ProductUserId *SharedWith; uint32_t SharedWithCount; const void *Payload; uint32_t PayloadLengthBytes;));

EOS_STRUCT(EOS_Widgets_CreateWidgetCallbackInfo, (EOS_EResult ResultCode; void *ClientData; EOS_ProductUserId LocalUserId; EOS_WidgetId WidgetId; uint32_t RevisionCount; const char *Note_DEPRECATED;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnCreateWidgetCallback, const EOS_Widgets_CreateWidgetCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_AddNotifyWidgetChangedOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_WidgetChangedCallbackInfo, (void *ClientData; EOS_WidgetId WidgetId; EOS_EWidgetShape Shape;));

EOS_STRUCT(EOS_Widgets_AddNotifyWidgetDeletedOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_WidgetDeletedCallbackInfo, (void *ClientData; EOS_WidgetId WidgetId; const void *Report;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnWidgetDeletedCallback, const EOS_Widgets_WidgetDeletedCallbackInfo *Data);

EOS_DECLARE_CALLBACK(EOS_Widgets_OnWidgetChangedCallback, const EOS_Widgets_WidgetChangedCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_GetWidgetNameOptions, (int32_t ApiVersion; EOS_WidgetId WidgetId;));

EOS_STRUCT(EOS_Widgets_GetRoomNameOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; const char *RoomId;));

EOS_ENUM(EOS_Widgets_EReadResult,
        EOS_WRR_ContinueReading = 1,
        EOS_WRR_FailRequest = 2,
        EOS_WRR_CancelRequest = 3);

EOS_ENUM(EOS_Widgets_EWriteResult,
        EOS_WWR_ContinueWriting = 1,
        EOS_WWR_CompleteRequest = 2,
        EOS_WWR_FailRequest = 3,
        EOS_WWR_CancelRequest = 4);

EOS_STRUCT(EOS_Widgets_ReadWidgetDataCallbackInfo, (void *ClientData; EOS_ProductUserId LocalUserId; const char *Filename; EOS_Bool bIsLastChunk; uint32_t DataChunkLengthBytes; const void *DataChunk;));

EOS_DECLARE_CALLBACK_RETVALUE(EOS_Widgets_EReadResult, EOS_Widgets_OnReadWidgetDataCallback, const EOS_Widgets_ReadWidgetDataCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_WriteWidgetDataCallbackInfo, (void *ClientData; EOS_ProductUserId LocalUserId; uint32_t DataBufferLengthBytes;));

EOS_DECLARE_CALLBACK_RETVALUE(EOS_Widgets_EWriteResult, EOS_Widgets_OnWriteWidgetDataCallback, const EOS_Widgets_WriteWidgetDataCallbackInfo *Data, void *OutDataBuffer, uint32_t *OutDataWritten);

EOS_STRUCT(EOS_Widgets_TransferProgressCallbackInfo, (void *ClientData; uint32_t BytesTransferred; uint32_t TotalFileSizeBytes;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnTransferProgressCallback, const EOS_Widgets_TransferProgressCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_ReadWidgetOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; const char *Filename; uint32_t ReadChunkLengthBytes; EOS_Widgets_OnReadWidgetDataCallback ReadWidgetDataCallback; EOS_Widgets_OnTransferProgressCallback TransferProgressCallback;));

EOS_STRUCT(EOS_Widgets_ReadWidgetCallbackInfo, (EOS_EResult ResultCode; void *ClientData; EOS_ProductUserId LocalUserId; const char *Filename;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnReadWidgetCompleteCallback, const EOS_Widgets_ReadWidgetCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_WriteWidgetOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; const char *Filename; uint32_t ChunkLengthBytes; EOS_Widgets_OnWriteWidgetDataCallback WriteWidgetDataCallback; EOS_Widgets_OnTransferProgressCallback TransferProgressCallback;));

EOS_STRUCT(EOS_Widgets_WriteWidgetCallbackInfo, (EOS_EResult ResultCode; void *ClientData; EOS_ProductUserId LocalUserId; const char *Filename;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnWriteWidgetCompleteCallback, const EOS_Widgets_WriteWidgetCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_SoundBuffer, (int32_t ApiVersion; int16_t * Frames; uint32_t FramesCount; uint32_t SampleRate; uint32_t Channels;));

EOS_STRUCT(EOS_Widgets_SoundDevice, (int32_t ApiVersion; const char *Name; void *PlatformData;));

EOS_STRUCT(EOS_Widgets_PlaySoundOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; EOS_Widgets_SoundBuffer * Buffer; EOS_Widgets_SoundDevice * Device;));

EOS_STRUCT(EOS_Widgets_AddNotifySoundBeforePlayOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_SoundBeforePlayCallbackInfo, (void *ClientData; EOS_Widgets_SoundBuffer * Buffer;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnSoundBeforePlayCallback, const EOS_Widgets_SoundBeforePlayCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_QueryPortsOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_QueryPortsCallbackInfo, (EOS_EResult ResultCode; void *ClientData;));

EOS_DECLARE_CALLBACK(EOS_Widgets_OnQueryPortsCallback, const EOS_Widgets_QueryPortsCallbackInfo *Data);

EOS_STRUCT(EOS_Widgets_GetPortsCountOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_Widgets_CopyPortByIndexOptions, (int32_t ApiVersion; uint32_t PortIndex;));

EOS_STRUCT(EOS_Widgets_Port, (int32_t ApiVersion; const char *PortName;));

EOS_STRUCT(EOS_Widgets_GetWidgetStatusOptions, (int32_t ApiVersion; EOS_WidgetId WidgetId; uint32_t OutReasonLength;));

EOS_STRUCT(EOS_Widgets_Setting, (EOS_EAttributeType ValueType; EOS_Bool bIsDefaultValue; union {
    EOS_Bool AsBool;
    int64_t AsInt64;
    const char *AsUtf8;
} Value;));

EOS_STRUCT(EOS_Widgets_GetSettingOptions, (int32_t ApiVersion; EOS_EWidgetShape Shape; uint32_t OutValueBufferLength;));

EOS_STRUCT(EOS_Widgets_CopyWidgetDetailsHandleOptions, (int32_t ApiVersion; EOS_WidgetId WidgetId;));

EOS_STRUCT(EOS_Widgets_OldThingOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_WidgetDetails_GetPartCountOptions, (int32_t ApiVersion;));

EOS_STRUCT(EOS_WidgetDetails_GetPartOwnerByIndexOptions, (int32_t ApiVersion; uint32_t PartIndex;));

EOS_STRUCT(EOS_Widgets_GetTagsCountOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId;));

EOS_STRUCT(EOS_Widgets_GetTagByIndexOptions, (int32_t ApiVersion; EOS_ProductUserId LocalUserId; int32_t TagIndex;));

EOS_STRUCT(EOS_WidgetDetails_SetLabelOptions, (int32_t ApiVersion; const char *Label; EOS_Bool bPinned;));

EOS_STRUCT(EOS_WidgetDetails_Part, (int32_t ApiVersion; const char *Key; const char *Value;));

EOS_STRUCT(EOS_WidgetDetails_AddPartsOptions, (int32_t ApiVersion; int32_t PartsCount; const EOS_WidgetDetails_Part *Parts;));

EOS_STRUCT(EOS_WidgetDetails_SetAttributeOptions, (int32_t ApiVersion; const EOS_Widgets_AttributeData *Attribute; EOS_EWidgetShape Shape;));

EOS_DECLARE_FUNC(uint32_t)
EOS_Widgets_GetWidgetCount(EOS_HWidgets Handle, const EOS_Widgets_GetWidgetCountOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_CopyWidgetByIndex(EOS_HWidgets Handle, const EOS_Widgets_CopyWidgetByIndexOptions *Options, EOS_Widgets_Widget **OutWidgetInfo);
EOS_DECLARE_FUNC(void)
EOS_Widgets_Widget_Release(EOS_Widgets_Widget *Widget);
EOS_DECLARE_FUNC(void)
EOS_Widgets_CreateWidget(EOS_HWidgets Handle, const EOS_Widgets_CreateWidgetOptions *Options, void *ClientData, const EOS_Widgets_OnCreateWidgetCallback CompletionDelegate);
/**
 * Register for widget changes.
 * The delegate may be called from a thread other than the one from which the SDK is ticking.
 */
EOS_DECLARE_FUNC(EOS_NotificationId)
EOS_Widgets_AddNotifyWidgetChanged(EOS_HWidgets Handle, const EOS_Widgets_AddNotifyWidgetChangedOptions *Options, void *ClientData, const EOS_Widgets_OnWidgetChangedCallback NotificationFn);
EOS_DECLARE_FUNC(void)
EOS_Widgets_RemoveNotifyWidgetChanged(EOS_HWidgets Handle, EOS_NotificationId InId);
EOS_DECLARE_FUNC(EOS_NotificationId)
EOS_Widgets_AddNotifyWidgetDeleted(EOS_HWidgets Handle, const EOS_Widgets_AddNotifyWidgetDeletedOptions *Options, void *ClientData, const EOS_Widgets_OnWidgetDeletedCallback NotificationFn);
EOS_DECLARE_FUNC(void)
EOS_Widgets_RemoveNotifyWidgetDeleted(EOS_HWidgets Handle, EOS_NotificationId InId);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetSecret(EOS_HWidgets Handle, const EOS_Widgets_GetSecretOptions *Options, char *OutBuffer, int32_t *InOutBufferLength);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetWidgetName(EOS_HWidgets Handle, const EOS_Widgets_GetWidgetNameOptions *Options, char *OutBuffer, int32_t *InOutBufferLength);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetRoomName(EOS_HWidgets Handle, const EOS_Widgets_GetRoomNameOptions *Options, char *OutBuffer, uint32_t *InOutBufferLength);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_CopyWidgetDetailsHandle(EOS_HWidgets Handle, const EOS_Widgets_CopyWidgetDetailsHandleOptions *Options, EOS_HWidgetDetails *OutWidgetDetailsHandle);
EOS_DECLARE_FUNC(EOS_HWidgetTransfer)
EOS_Widgets_ReadWidget(EOS_HWidgets Handle, const EOS_Widgets_ReadWidgetOptions *ReadOptions, void *ClientData, const EOS_Widgets_OnReadWidgetCompleteCallback CompletionCallback);
EOS_DECLARE_FUNC(EOS_HWidgetTransfer)
EOS_Widgets_WriteWidget(EOS_HWidgets Handle, const EOS_Widgets_WriteWidgetOptions *WriteOptions, void *ClientData, const EOS_Widgets_OnWriteWidgetCompleteCallback CompletionCallback);
EOS_DECLARE_FUNC(void)
EOS_WidgetTransfer_Release(EOS_HWidgetTransfer Handle);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetTransfer_GetFileRequestState(EOS_HWidgetTransfer Handle);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetTransfer_GetFilename(EOS_HWidgetTransfer Handle, uint32_t FilenameStringBufferSizeBytes, char *OutStringBuffer, int32_t *OutStringLength);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetTransfer_CancelRequest(EOS_HWidgetTransfer Handle);
/** DEPRECATED! Use EOS_Widgets_GetWidgetCount instead. */
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_OldThing(EOS_HWidgets Handle, const EOS_Widgets_OldThingOptions *Options);
EOS_DECLARE_FUNC(uint32_t)
EOS_WidgetDetails_GetPartCount(EOS_HWidgetDetails Handle, const EOS_WidgetDetails_GetPartCountOptions *Options);
EOS_DECLARE_FUNC(EOS_ProductUserId)
EOS_WidgetDetails_GetPartOwnerByIndex(EOS_HWidgetDetails Handle, const EOS_WidgetDetails_GetPartOwnerByIndexOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetTagsCount(EOS_HWidgets Handle, const EOS_Widgets_GetTagsCountOptions *Options, int32_t *OutTagsCount);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetTagByIndex(EOS_HWidgets Handle, const EOS_Widgets_GetTagByIndexOptions *Options, char *OutBuffer, int32_t *InOutBufferLength);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetDetails_SetLabel(EOS_HWidgetDetails Handle, const EOS_WidgetDetails_SetLabelOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetDetails_AddParts(EOS_HWidgetDetails Handle, const EOS_WidgetDetails_AddPartsOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_WidgetDetails_SetAttribute(EOS_HWidgetDetails Handle, const EOS_WidgetDetails_SetAttributeOptions *Options);
EOS_DECLARE_FUNC(void)
EOS_WidgetDetails_Release(EOS_HWidgetDetails WidgetDetailsHandle);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_PlaySound(EOS_HWidgets Handle, const EOS_Widgets_PlaySoundOptions *Options);
/**
 * Register for sounds about to play.
 * The delegate may be called from a thread other than the one from which the SDK is ticking.
 */
EOS_DECLARE_FUNC(EOS_NotificationId)
EOS_Widgets_AddNotifySoundBeforePlay(EOS_HWidgets Handle, const EOS_Widgets_AddNotifySoundBeforePlayOptions *Options, void *ClientData, const EOS_Widgets_OnSoundBeforePlayCallback NotificationFn);
EOS_DECLARE_FUNC(void)
EOS_Widgets_RemoveNotifySoundBeforePlay(EOS_HWidgets Handle, EOS_NotificationId InId);
EOS_DECLARE_FUNC(void)
EOS_Widgets_QueryPorts(EOS_HWidgets Handle, const EOS_Widgets_QueryPortsOptions *Options, void *ClientData, const EOS_Widgets_OnQueryPortsCallback CompletionDelegate);
EOS_DECLARE_FUNC(uint32_t)
EOS_Widgets_GetPortsCount(EOS_HWidgets Handle, const EOS_Widgets_GetPortsCountOptions *Options);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_CopyPortByIndex(EOS_HWidgets Handle, const EOS_Widgets_CopyPortByIndexOptions *Options, EOS_Widgets_Port **OutPort);
EOS_DECLARE_FUNC(void)
EOS_Widgets_Port_Release(EOS_Widgets_Port *Port);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetWidgetStatus(EOS_HWidgets Handle, const EOS_Widgets_GetWidgetStatusOptions *Options, EOS_EWidgetShape *OutShape, char *OutReason);
EOS_DECLARE_FUNC(EOS_EResult)
EOS_Widgets_GetSetting(EOS_HWidgets Handle, const EOS_Widgets_GetSettingOptions *Options, EOS_Widgets_Setting *OutSetting, char *OutValueBuffer);
EOS_DECLARE_FUNC(EOS_HWidgets)
EOS_Platform_GetWidgetsInterface(EOS_HPlatform Handle);
