#include "eosg_system_auth.h"

#import <AuthenticationServices/AuthenticationServices.h>
#import <EOSSDK/eos_ios.h>
#import <UIKit/UIKit.h>

@interface EOSGPresentationContextProvider : NSObject <ASWebAuthenticationPresentationContextProviding>
@end

@implementation EOSGPresentationContextProvider

- (ASPresentationAnchor)presentationAnchorForWebAuthenticationSession:(ASWebAuthenticationSession *)session {
    UIWindow *fallback = nil;
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:[UIWindowScene class]]) {
            continue;
        }
        for (UIWindow *window in ((UIWindowScene *)scene).windows) {
            if (window.isKeyWindow) {
                return window;
            }
            if (fallback == nil) {
                fallback = window;
            }
        }
    }
    id<UIApplicationDelegate> delegate = UIApplication.sharedApplication.delegate;
    if (fallback == nil && [delegate respondsToSelector:@selector(window)]) {
        fallback = delegate.window;
    }
    return fallback;
}

@end

void *eosg_system_auth_credentials_options() {
    static EOSGPresentationContextProvider *provider = [EOSGPresentationContextProvider new];
    static EOS_IOS_Auth_CredentialsOptions options;
    options = {};
    options.ApiVersion = EOS_IOS_AUTH_CREDENTIALSOPTIONS_API_LATEST;
    options.PresentationContextProviding = (void *)CFBridgingRetain(provider);
    return &options;
}
