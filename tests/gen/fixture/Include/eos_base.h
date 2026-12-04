#pragma once
#include <stddef.h>
#include <stdint.h>

#define EOS_UNPAREN(...) __VA_ARGS__
#define EOS_DECLARE_FUNC(return_type) return_type
#define EOS_STRUCT(name, fields) \
    typedef struct _tag##name {  \
        EOS_UNPAREN fields       \
    } name
#define EOS_ENUM(name, ...) typedef enum name { __VA_ARGS__ } name
#define EOS_DECLARE_CALLBACK(name, ...) typedef void (*name)(__VA_ARGS__)
#define EOS_DECLARE_CALLBACK_RETVALUE(return_type, name, ...) typedef return_type (*name)(__VA_ARGS__)

typedef int32_t EOS_Bool;
typedef uint64_t EOS_NotificationId;
typedef struct EOS_ProductUserIdDetails *EOS_ProductUserId;
typedef struct EOS_EpicAccountIdDetails *EOS_EpicAccountId;

EOS_ENUM(EOS_EResult,
        EOS_Success = 0,
        EOS_InvalidParameters = 10,
        EOS_InvalidState = 38,
        EOS_Widgets_Broken = 1000);

typedef uint32_t EOS_WidgetPlatformType;
#define EOS_WPT_Unknown 0
#define EOS_WPT_Big 100
