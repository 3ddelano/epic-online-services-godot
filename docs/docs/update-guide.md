# Update Guide

Follow these steps to update to a newer version of the plugin:

1. Disable the plugin in the Editor in `Project -> Project Setings -> Plugins`.
2. Delete the `res://addons/epic-online-services-godot` folder.
3. Now you can install the newer version using any of the methods described in [Installation](/docs/installation) section
4. After installing, enable the plugin and restart the Editor.
## Breaking changes

### Result, LogCategory and the shared enums follow the SDK

`EOS.Result`, `EOS.Logging.LogCategory`, `EOS.Logging.LogLevel` and the top-level enums of `eos.gd` (`ExternalAccountType`, `ExternalCredentialType`, `OnlinePlatformType`, `LoginStatus`, `AttributeType`, `AntiCheatCommon*`, `AntiCheatClientMode`) are generated from the EOS SDK headers. Their members are the SDK names without the shared prefix, so `EOS_Auth_InvalidToken` is `EOS.Result.Auth_InvalidToken` and `EOS.result_str()` returns that name. `EOS.Result` also gains the SDK's deprecated `MissingParameters_DEPRECATED` and `Connect_LinkAccountFailedMissingNintendoIdAccount_DEPRECATED`. The same names apply in C# (`EOSG.Result.Auth_InvalidToken`, `EOSG.Logging.LogCategory.ALL_CATEGORIES`).

Code that compares `EOS.result_str()` with a name, or looks a member up by name (`EOS.Result["AuthInvalidToken"]`), needs the new name too.

| Before | After |
| --- | --- |
| `EOS.Logging.LogCategory.Ui` | `EOS.Logging.LogCategory.UI` |
| `EOS.Logging.LogCategory.Kws` | `EOS.Logging.LogCategory.KWS` |
| `EOS.Logging.LogCategory.Rtc` | `EOS.Logging.LogCategory.RTC` |
| `EOS.Logging.LogCategory.Http` | `EOS.Logging.LogCategory.HTTP` |
| `EOS.Logging.LogCategory.AllCategories` | `EOS.Logging.LogCategory.ALL_CATEGORIES` |
| `EOS.ExternalCredentialType.None` | Removed, it is not in the SDK. `EOS.Connect.Credentials.type` now defaults to `0` (`Epic`) like a zeroed SDK struct instead of `-1`: set it to the credential type you log in with |
| C#: `EOSG.Logging.SetLogLevel(long category, long level)` | `SetLogLevel(Logging.LogCategory category, Logging.LogLevel level)` |
| `EOS.Result.TokenNotAccount` | `EOS.Result.Token_Not_Account` |
| `EOS.Result.MissingRole` | `EOS.Result.Missing_Role` |
| `EOS.Result.MissingFeature` | `EOS.Result.Missing_Feature` |
| `EOS.Result.InvalidSandbox` | `EOS.Result.Invalid_Sandbox` |
| `EOS.Result.InvalidDeployment` | `EOS.Result.Invalid_Deployment` |
| `EOS.Result.InvalidProduct` | `EOS.Result.Invalid_Product` |
| `EOS.Result.InvalidProductUserID` | `EOS.Result.Invalid_ProductUserID` |
| `EOS.Result.AuthAccountLocked` | `EOS.Result.Auth_AccountLocked` |
| `EOS.Result.AuthAccountLockedForUpdate` | `EOS.Result.Auth_AccountLockedForUpdate` |
| `EOS.Result.AuthInvalidRefreshToken` | `EOS.Result.Auth_InvalidRefreshToken` |
| `EOS.Result.AuthInvalidToken` | `EOS.Result.Auth_InvalidToken` |
| `EOS.Result.AuthAuthenticationFailure` | `EOS.Result.Auth_AuthenticationFailure` |
| `EOS.Result.AuthInvalidPlatformToken` | `EOS.Result.Auth_InvalidPlatformToken` |
| `EOS.Result.AuthWrongAccount` | `EOS.Result.Auth_WrongAccount` |
| `EOS.Result.AuthWrongClient` | `EOS.Result.Auth_WrongClient` |
| `EOS.Result.AuthFullAccountRequired` | `EOS.Result.Auth_FullAccountRequired` |
| `EOS.Result.AuthHeadlessAccountRequired` | `EOS.Result.Auth_HeadlessAccountRequired` |
| `EOS.Result.AuthPasswordResetRequired` | `EOS.Result.Auth_PasswordResetRequired` |
| `EOS.Result.AuthPasswordCannotBeReused` | `EOS.Result.Auth_PasswordCannotBeReused` |
| `EOS.Result.AuthExpired` | `EOS.Result.Auth_Expired` |
| `EOS.Result.AuthScopeConsentRequired` | `EOS.Result.Auth_ScopeConsentRequired` |
| `EOS.Result.AuthApplicationNotFound` | `EOS.Result.Auth_ApplicationNotFound` |
| `EOS.Result.AuthScopeNotFound` | `EOS.Result.Auth_ScopeNotFound` |
| `EOS.Result.AuthAccountFeatureRestricted` | `EOS.Result.Auth_AccountFeatureRestricted` |
| `EOS.Result.AuthAccountPortalLoadError` | `EOS.Result.Auth_AccountPortalLoadError` |
| `EOS.Result.AuthCorrectiveActionRequired` | `EOS.Result.Auth_CorrectiveActionRequired` |
| `EOS.Result.AuthPinGrantCode` | `EOS.Result.Auth_PinGrantCode` |
| `EOS.Result.AuthPinGrantExpired` | `EOS.Result.Auth_PinGrantExpired` |
| `EOS.Result.AuthPinGrantPending` | `EOS.Result.Auth_PinGrantPending` |
| `EOS.Result.AuthExternalAuthNotLinked` | `EOS.Result.Auth_ExternalAuthNotLinked` |
| `EOS.Result.AuthExternalAuthRevoked` | `EOS.Result.Auth_ExternalAuthRevoked` |
| `EOS.Result.AuthExternalAuthInvalid` | `EOS.Result.Auth_ExternalAuthInvalid` |
| `EOS.Result.AuthExternalAuthRestricted` | `EOS.Result.Auth_ExternalAuthRestricted` |
| `EOS.Result.AuthExternalAuthCannotLogin` | `EOS.Result.Auth_ExternalAuthCannotLogin` |
| `EOS.Result.AuthExternalAuthExpired` | `EOS.Result.Auth_ExternalAuthExpired` |
| `EOS.Result.AuthExternalAuthIsLastLoginType` | `EOS.Result.Auth_ExternalAuthIsLastLoginType` |
| `EOS.Result.AuthExchangeCodeNotFound` | `EOS.Result.Auth_ExchangeCodeNotFound` |
| `EOS.Result.AuthOriginatingExchangeCodeSessionExpired` | `EOS.Result.Auth_OriginatingExchangeCodeSessionExpired` |
| `EOS.Result.AuthAccountNotActive` | `EOS.Result.Auth_AccountNotActive` |
| `EOS.Result.AuthMFARequired` | `EOS.Result.Auth_MFARequired` |
| `EOS.Result.AuthParentalControls` | `EOS.Result.Auth_ParentalControls` |
| `EOS.Result.AuthNoRealId` | `EOS.Result.Auth_NoRealId` |
| `EOS.Result.AuthUserInterfaceRequired` | `EOS.Result.Auth_UserInterfaceRequired` |
| `EOS.Result.FriendsInviteAwaitingAcceptance` | `EOS.Result.Friends_InviteAwaitingAcceptance` |
| `EOS.Result.FriendsNoInvitation` | `EOS.Result.Friends_NoInvitation` |
| `EOS.Result.FriendsAlreadyFriends` | `EOS.Result.Friends_AlreadyFriends` |
| `EOS.Result.FriendsNotFriends` | `EOS.Result.Friends_NotFriends` |
| `EOS.Result.FriendsTargetUserTooManyInvites` | `EOS.Result.Friends_TargetUserTooManyInvites` |
| `EOS.Result.FriendsLocalUserTooManyInvites` | `EOS.Result.Friends_LocalUserTooManyInvites` |
| `EOS.Result.FriendsTargetUserFriendLimitExceeded` | `EOS.Result.Friends_TargetUserFriendLimitExceeded` |
| `EOS.Result.FriendsLocalUserFriendLimitExceeded` | `EOS.Result.Friends_LocalUserFriendLimitExceeded` |
| `EOS.Result.PresenceDataInvalid` | `EOS.Result.Presence_DataInvalid` |
| `EOS.Result.PresenceDataLengthInvalid` | `EOS.Result.Presence_DataLengthInvalid` |
| `EOS.Result.PresenceDataKeyInvalid` | `EOS.Result.Presence_DataKeyInvalid` |
| `EOS.Result.PresenceDataKeyLengthInvalid` | `EOS.Result.Presence_DataKeyLengthInvalid` |
| `EOS.Result.PresenceDataValueInvalid` | `EOS.Result.Presence_DataValueInvalid` |
| `EOS.Result.PresenceDataValueLengthInvalid` | `EOS.Result.Presence_DataValueLengthInvalid` |
| `EOS.Result.PresenceRichTextInvalid` | `EOS.Result.Presence_RichTextInvalid` |
| `EOS.Result.PresenceRichTextLengthInvalid` | `EOS.Result.Presence_RichTextLengthInvalid` |
| `EOS.Result.PresenceStatusInvalid` | `EOS.Result.Presence_StatusInvalid` |
| `EOS.Result.PresenceRichTextNotSupported` | `EOS.Result.Presence_RichTextNotSupported` |
| `EOS.Result.PresenceTemplateNotSupported` | `EOS.Result.Presence_TemplateNotSupported` |
| `EOS.Result.PresenceTemplateIdInvalid` | `EOS.Result.Presence_TemplateIdInvalid` |
| `EOS.Result.PresenceTemplateTypeInvalid` | `EOS.Result.Presence_TemplateTypeInvalid` |
| `EOS.Result.PresenceTemplateKeyInvalid` | `EOS.Result.Presence_TemplateKeyInvalid` |
| `EOS.Result.PresenceTemplateValueInvalid` | `EOS.Result.Presence_TemplateValueInvalid` |
| `EOS.Result.PresenceTemplateNotFound` | `EOS.Result.Presence_TemplateNotFound` |
| `EOS.Result.PresenceTemplateInvalidVariableInput` | `EOS.Result.Presence_TemplateInvalidVariableInput` |
| `EOS.Result.PresenceTemplateLocalizationServerError` | `EOS.Result.Presence_TemplateLocalizationServerError` |
| `EOS.Result.PresenceTemplateUnknownError` | `EOS.Result.Presence_TemplateUnknownError` |
| `EOS.Result.EcomEntitlementStale` | `EOS.Result.Ecom_EntitlementStale` |
| `EOS.Result.EcomCatalogOfferStale` | `EOS.Result.Ecom_CatalogOfferStale` |
| `EOS.Result.EcomCatalogItemStale` | `EOS.Result.Ecom_CatalogItemStale` |
| `EOS.Result.EcomCatalogOfferPriceInvalid` | `EOS.Result.Ecom_CatalogOfferPriceInvalid` |
| `EOS.Result.EcomCheckoutLoadError` | `EOS.Result.Ecom_CheckoutLoadError` |
| `EOS.Result.EcomPurchaseProcessing` | `EOS.Result.Ecom_PurchaseProcessing` |
| `EOS.Result.EcomCatalogOfferInvalid` | `EOS.Result.Ecom_CatalogOfferInvalid` |
| `EOS.Result.EcomCheckoutCTCUnavailable` | `EOS.Result.Ecom_CheckoutCTCUnavailable` |
| `EOS.Result.SessionsSessionInProgress` | `EOS.Result.Sessions_SessionInProgress` |
| `EOS.Result.SessionsTooManyPlayers` | `EOS.Result.Sessions_TooManyPlayers` |
| `EOS.Result.SessionsNoPermission` | `EOS.Result.Sessions_NoPermission` |
| `EOS.Result.SessionsSessionAlreadyExists` | `EOS.Result.Sessions_SessionAlreadyExists` |
| `EOS.Result.SessionsInvalidLock` | `EOS.Result.Sessions_InvalidLock` |
| `EOS.Result.SessionsInvalidSession` | `EOS.Result.Sessions_InvalidSession` |
| `EOS.Result.SessionsSandboxNotAllowed` | `EOS.Result.Sessions_SandboxNotAllowed` |
| `EOS.Result.SessionsInviteFailed` | `EOS.Result.Sessions_InviteFailed` |
| `EOS.Result.SessionsInviteNotFound` | `EOS.Result.Sessions_InviteNotFound` |
| `EOS.Result.SessionsUpsertNotAllowed` | `EOS.Result.Sessions_UpsertNotAllowed` |
| `EOS.Result.SessionsAggregationFailed` | `EOS.Result.Sessions_AggregationFailed` |
| `EOS.Result.SessionsHostAtCapacity` | `EOS.Result.Sessions_HostAtCapacity` |
| `EOS.Result.SessionsSandboxAtCapacity` | `EOS.Result.Sessions_SandboxAtCapacity` |
| `EOS.Result.SessionsSessionNotAnonymous` | `EOS.Result.Sessions_SessionNotAnonymous` |
| `EOS.Result.SessionsOutOfSync` | `EOS.Result.Sessions_OutOfSync` |
| `EOS.Result.SessionsTooManyInvites` | `EOS.Result.Sessions_TooManyInvites` |
| `EOS.Result.SessionsPresenceSessionExists` | `EOS.Result.Sessions_PresenceSessionExists` |
| `EOS.Result.SessionsDeploymentAtCapacity` | `EOS.Result.Sessions_DeploymentAtCapacity` |
| `EOS.Result.SessionsNotAllowed` | `EOS.Result.Sessions_NotAllowed` |
| `EOS.Result.SessionsPlayerSanctioned` | `EOS.Result.Sessions_PlayerSanctioned` |
| `EOS.Result.PlayerDataStorageFilenameInvalid` | `EOS.Result.PlayerDataStorage_FilenameInvalid` |
| `EOS.Result.PlayerDataStorageFilenameLengthInvalid` | `EOS.Result.PlayerDataStorage_FilenameLengthInvalid` |
| `EOS.Result.PlayerDataStorageFilenameInvalidChars` | `EOS.Result.PlayerDataStorage_FilenameInvalidChars` |
| `EOS.Result.PlayerDataStorageFileSizeTooLarge` | `EOS.Result.PlayerDataStorage_FileSizeTooLarge` |
| `EOS.Result.PlayerDataStorageFileSizeInvalid` | `EOS.Result.PlayerDataStorage_FileSizeInvalid` |
| `EOS.Result.PlayerDataStorageFileHandleInvalid` | `EOS.Result.PlayerDataStorage_FileHandleInvalid` |
| `EOS.Result.PlayerDataStorageDataInvalid` | `EOS.Result.PlayerDataStorage_DataInvalid` |
| `EOS.Result.PlayerDataStorageDataLengthInvalid` | `EOS.Result.PlayerDataStorage_DataLengthInvalid` |
| `EOS.Result.PlayerDataStorageStartIndexInvalid` | `EOS.Result.PlayerDataStorage_StartIndexInvalid` |
| `EOS.Result.PlayerDataStorageRequestInProgress` | `EOS.Result.PlayerDataStorage_RequestInProgress` |
| `EOS.Result.PlayerDataStorageUserThrottled` | `EOS.Result.PlayerDataStorage_UserThrottled` |
| `EOS.Result.PlayerDataStorageEncryptionKeyNotSet` | `EOS.Result.PlayerDataStorage_EncryptionKeyNotSet` |
| `EOS.Result.PlayerDataStorageUserErrorFromDataCallback` | `EOS.Result.PlayerDataStorage_UserErrorFromDataCallback` |
| `EOS.Result.PlayerDataStorageFileHeaderHasNewerVersion` | `EOS.Result.PlayerDataStorage_FileHeaderHasNewerVersion` |
| `EOS.Result.PlayerDataStorageFileCorrupted` | `EOS.Result.PlayerDataStorage_FileCorrupted` |
| `EOS.Result.ConnectExternalTokenValidationFailed` | `EOS.Result.Connect_ExternalTokenValidationFailed` |
| `EOS.Result.ConnectUserAlreadyExists` | `EOS.Result.Connect_UserAlreadyExists` |
| `EOS.Result.ConnectAuthExpired` | `EOS.Result.Connect_AuthExpired` |
| `EOS.Result.ConnectInvalidToken` | `EOS.Result.Connect_InvalidToken` |
| `EOS.Result.ConnectUnsupportedTokenType` | `EOS.Result.Connect_UnsupportedTokenType` |
| `EOS.Result.ConnectLinkAccountFailed` | `EOS.Result.Connect_LinkAccountFailed` |
| `EOS.Result.ConnectExternalServiceUnavailable` | `EOS.Result.Connect_ExternalServiceUnavailable` |
| `EOS.Result.ConnectExternalServiceConfigurationFailure` | `EOS.Result.Connect_ExternalServiceConfigurationFailure` |
| `EOS.Result.SocialOverlayLoadError` | `EOS.Result.UI_SocialOverlayLoadError` |
| `EOS.Result.InconsistentVirtualMemoryFunctions` | `EOS.Result.UI_InconsistentVirtualMemoryFunctions` |
| `EOS.Result.LobbyNotOwner` | `EOS.Result.Lobby_NotOwner` |
| `EOS.Result.LobbyInvalidLock` | `EOS.Result.Lobby_InvalidLock` |
| `EOS.Result.LobbyLobbyAlreadyExists` | `EOS.Result.Lobby_LobbyAlreadyExists` |
| `EOS.Result.LobbySessionInProgress` | `EOS.Result.Lobby_SessionInProgress` |
| `EOS.Result.LobbyTooManyPlayers` | `EOS.Result.Lobby_TooManyPlayers` |
| `EOS.Result.LobbyNoPermission` | `EOS.Result.Lobby_NoPermission` |
| `EOS.Result.LobbyInvalidSession` | `EOS.Result.Lobby_InvalidSession` |
| `EOS.Result.LobbySandboxNotAllowed` | `EOS.Result.Lobby_SandboxNotAllowed` |
| `EOS.Result.LobbyInviteFailed` | `EOS.Result.Lobby_InviteFailed` |
| `EOS.Result.LobbyInviteNotFound` | `EOS.Result.Lobby_InviteNotFound` |
| `EOS.Result.LobbyUpsertNotAllowed` | `EOS.Result.Lobby_UpsertNotAllowed` |
| `EOS.Result.LobbyAggregationFailed` | `EOS.Result.Lobby_AggregationFailed` |
| `EOS.Result.LobbyHostAtCapacity` | `EOS.Result.Lobby_HostAtCapacity` |
| `EOS.Result.LobbySandboxAtCapacity` | `EOS.Result.Lobby_SandboxAtCapacity` |
| `EOS.Result.LobbyTooManyInvites` | `EOS.Result.Lobby_TooManyInvites` |
| `EOS.Result.LobbyDeploymentAtCapacity` | `EOS.Result.Lobby_DeploymentAtCapacity` |
| `EOS.Result.LobbyNotAllowed` | `EOS.Result.Lobby_NotAllowed` |
| `EOS.Result.LobbyMemberUpdateOnly` | `EOS.Result.Lobby_MemberUpdateOnly` |
| `EOS.Result.LobbyPresenceLobbyExists` | `EOS.Result.Lobby_PresenceLobbyExists` |
| `EOS.Result.LobbyVoiceNotEnabled` | `EOS.Result.Lobby_VoiceNotEnabled` |
| `EOS.Result.LobbyPlatformNotAllowed` | `EOS.Result.Lobby_PlatformNotAllowed` |
| `EOS.Result.TitleStorageUserErrorFromDataCallback` | `EOS.Result.TitleStorage_UserErrorFromDataCallback` |
| `EOS.Result.TitleStorageEncryptionKeyNotSet` | `EOS.Result.TitleStorage_EncryptionKeyNotSet` |
| `EOS.Result.TitleStorageFileCorrupted` | `EOS.Result.TitleStorage_FileCorrupted` |
| `EOS.Result.TitleStorageFileHeaderHasNewerVersion` | `EOS.Result.TitleStorage_FileHeaderHasNewerVersion` |
| `EOS.Result.ModsModSdkProcessIsAlreadyRunning` | `EOS.Result.Mods_ModSdkProcessIsAlreadyRunning` |
| `EOS.Result.ModsModSdkCommandIsEmpty` | `EOS.Result.Mods_ModSdkCommandIsEmpty` |
| `EOS.Result.ModsModSdkProcessCreationFailed` | `EOS.Result.Mods_ModSdkProcessCreationFailed` |
| `EOS.Result.ModsCriticalError` | `EOS.Result.Mods_CriticalError` |
| `EOS.Result.ModsToolInternalError` | `EOS.Result.Mods_ToolInternalError` |
| `EOS.Result.ModsIPCFailure` | `EOS.Result.Mods_IPCFailure` |
| `EOS.Result.ModsInvalidIPCResponse` | `EOS.Result.Mods_InvalidIPCResponse` |
| `EOS.Result.ModsURILaunchFailure` | `EOS.Result.Mods_URILaunchFailure` |
| `EOS.Result.ModsModIsNotInstalled` | `EOS.Result.Mods_ModIsNotInstalled` |
| `EOS.Result.ModsUserDoesNotOwnTheGame` | `EOS.Result.Mods_UserDoesNotOwnTheGame` |
| `EOS.Result.ModsOfferRequestByIdInvalidResult` | `EOS.Result.Mods_OfferRequestByIdInvalidResult` |
| `EOS.Result.ModsCouldNotFindOffer` | `EOS.Result.Mods_CouldNotFindOffer` |
| `EOS.Result.ModsOfferRequestByIdFailure` | `EOS.Result.Mods_OfferRequestByIdFailure` |
| `EOS.Result.ModsPurchaseFailure` | `EOS.Result.Mods_PurchaseFailure` |
| `EOS.Result.ModsInvalidGameInstallInfo` | `EOS.Result.Mods_InvalidGameInstallInfo` |
| `EOS.Result.ModsCannotGetManifestLocation` | `EOS.Result.Mods_CannotGetManifestLocation` |
| `EOS.Result.ModsUnsupportedOS` | `EOS.Result.Mods_UnsupportedOS` |
| `EOS.Result.AntiCheatClientProtectionNotAvailable` | `EOS.Result.AntiCheat_ClientProtectionNotAvailable` |
| `EOS.Result.AntiCheatInvalidMode` | `EOS.Result.AntiCheat_InvalidMode` |
| `EOS.Result.AntiCheatClientProductIdMismatch` | `EOS.Result.AntiCheat_ClientProductIdMismatch` |
| `EOS.Result.AntiCheatClientSandboxIdMismatch` | `EOS.Result.AntiCheat_ClientSandboxIdMismatch` |
| `EOS.Result.AntiCheatProtectMessageSessionKeyRequired` | `EOS.Result.AntiCheat_ProtectMessageSessionKeyRequired` |
| `EOS.Result.AntiCheatProtectMessageValidationFailed` | `EOS.Result.AntiCheat_ProtectMessageValidationFailed` |
| `EOS.Result.AntiCheatProtectMessageInitializationFailed` | `EOS.Result.AntiCheat_ProtectMessageInitializationFailed` |
| `EOS.Result.AntiCheatPeerAlreadyRegistered` | `EOS.Result.AntiCheat_PeerAlreadyRegistered` |
| `EOS.Result.AntiCheatPeerNotFound` | `EOS.Result.AntiCheat_PeerNotFound` |
| `EOS.Result.AntiCheatPeerNotProtected` | `EOS.Result.AntiCheat_PeerNotProtected` |
| `EOS.Result.AntiCheatClientDeploymentIdMismatch` | `EOS.Result.AntiCheat_ClientDeploymentIdMismatch` |
| `EOS.Result.AntiCheatDeviceIdAuthIsNotSupported` | `EOS.Result.AntiCheat_DeviceIdAuthIsNotSupported` |
| `EOS.Result.TooManyParticipants` | `EOS.Result.RTC_TooManyParticipants` |
| `EOS.Result.RoomAlreadyExists` | `EOS.Result.RTC_RoomAlreadyExists` |
| `EOS.Result.UserKicked` | `EOS.Result.RTC_UserKicked` |
| `EOS.Result.UserBanned` | `EOS.Result.RTC_UserBanned` |
| `EOS.Result.RoomWasLeft` | `EOS.Result.RTC_RoomWasLeft` |
| `EOS.Result.ReconnectionTimegateExpired` | `EOS.Result.RTC_ReconnectionTimegateExpired` |
| `EOS.Result.ShutdownInvoked` | `EOS.Result.RTC_ShutdownInvoked` |
| `EOS.Result.UserIsInBlocklist` | `EOS.Result.RTC_UserIsInBlocklist` |
| `EOS.Result.AllocationFailed` | `EOS.Result.RTC_AllocationFailed` |
| `EOS.Result.VoiceModerationModeMismatch` | `EOS.Result.RTC_VoiceModerationModeMismatch` |
| `EOS.Result.EmptyRecord` | `EOS.Result.RTC_EmptyRecord` |
| `EOS.Result.RoomOptionsMismatch` | `EOS.Result.RTC_RoomOptionsMismatch` |
| `EOS.Result.RoomNotFound` | `EOS.Result.RTC_RoomNotFound` |
| `EOS.Result.DuplicateSession` | `EOS.Result.RTC_DuplicateSession` |
| `EOS.Result.ProgressionSnapshotSnapshotIdUnavailable` | `EOS.Result.ProgressionSnapshot_SnapshotIdUnavailable` |
| `EOS.Result.ParentEmailMissing` | `EOS.Result.KWS_ParentEmailMissing` |
| `EOS.Result.UserGraduated` | `EOS.Result.KWS_UserGraduated` |
| `EOS.Result.AndroidJavaVMNotStored` | `EOS.Result.Android_JavaVMNotStored` |
| `EOS.Result.ReservedMustReferenceLocalVM` | `EOS.Result.Android_ReservedMustReferenceLocalVM` |
| `EOS.Result.ReservedMustBeNull` | `EOS.Result.Android_ReservedMustBeNull` |
| `EOS.Result.PermissionRequiredPatchAvailable` | `EOS.Result.Permission_RequiredPatchAvailable` |
| `EOS.Result.PermissionRequiredSystemUpdate` | `EOS.Result.Permission_RequiredSystemUpdate` |
| `EOS.Result.PermissionAgeRestrictionFailure` | `EOS.Result.Permission_AgeRestrictionFailure` |
| `EOS.Result.PermissionAccountTypeFailure` | `EOS.Result.Permission_AccountTypeFailure` |
| `EOS.Result.PermissionChatRestriction` | `EOS.Result.Permission_ChatRestriction` |
| `EOS.Result.PermissionUGCRestriction` | `EOS.Result.Permission_UGCRestriction` |
| `EOS.Result.PermissionOnlinePlayRestricted` | `EOS.Result.Permission_OnlinePlayRestricted` |
| `EOS.Result.DesktopCrossplayApplicationNotBootstrapped` | `EOS.Result.DesktopCrossplay_ApplicationNotBootstrapped` |
| `EOS.Result.DesktopCrossplayServiceNotInstalled` | `EOS.Result.DesktopCrossplay_ServiceNotInstalled` |
| `EOS.Result.DesktopCrossplayServiceStartFailed` | `EOS.Result.DesktopCrossplay_ServiceStartFailed` |
| `EOS.Result.DesktopCrossplayServiceNotRunning` | `EOS.Result.DesktopCrossplay_ServiceNotRunning` |
| `EOS.Result.CustomInvitesInviteFailed` | `EOS.Result.CustomInvites_InviteFailed` |
| `EOS.Result.UserInfoBestDisplayNameIndeterminate` | `EOS.Result.UserInfo_BestDisplayNameIndeterminate` |
| `EOS.Result.OnNetworkRequestedDeprecatedCallbackNotSet` | `EOS.Result.ConsoleInit_OnNetworkRequestedDeprecatedCallbackNotSet` |
| `EOS.Result.CacheStorageSizeKBNotMultipleOf16` | `EOS.Result.ConsoleInit_CacheStorage_SizeKBNotMultipleOf16` |
| `EOS.Result.CacheStorageSizeKBBelowMinimumSize` | `EOS.Result.ConsoleInit_CacheStorage_SizeKBBelowMinimumSize` |
| `EOS.Result.CacheStorageSizeKBExceedsMaximumSize` | `EOS.Result.ConsoleInit_CacheStorage_SizeKBExceedsMaximumSize` |
| `EOS.Result.CacheStorageIndexOutOfRangeRange` | `EOS.Result.ConsoleInit_CacheStorage_IndexOutOfRangeRange` |

### Non-SDK helpers moved out of `eos.gd`

The low-level API now only has EOS SDK calls and shapes:

| Before | After |
| --- | --- |
| `EOS.is_success(value)` accepted a `bool` and returned it | Takes only an `EOS.Result` or a result Dictionary with `result_code`. Any other value logs an error and returns `false`. `EOS.Platform.PlatformInterface.create()` and `HPlatform.create_platform_async()` return a `bool`: test it directly |
| `EOS.Logging.LogMessage` | `HLogMessage`, emitted by `HPlatform.log_msg` with the same `category`, `level` and `message`. `IEOS.logging_interface_callback` still sends the SDK's Dictionary |
| `EOS.Logging.LogMessage.from(dict)` | `HLogMessage.new().from_dict(dict)` |
| `EOS.Auth.AuthInterface.copy_user_auth_token()` returned `token` as an `EOS.Auth.Token` | `token` is a Dictionary with the same keys, like other copy results, and `null` when the SDK returns no token. To pass it to `verify_user_auth`, use `EOS.Auth.Token.new().from_dict(ret.token)` |
| `EOS.AntiCheatClient.AntiCheatClientInterface.is_available()` and `IEOS.anticheat_client_interface_is_available()` | Removed. `get_module_build_id()` returns `EOS.Result.InvalidState` when the game was not started through the anti-cheat bootstrapper |
| C#: `EOSG.Auth.CopyUserAuthTokenResult.Token` was an `Options` | `TokenData` |

### Removed `eos.gd` members

These members had no EOS SDK counterpart and are removed from `eos.gd` and the C# wrappers:

| Before | After |
| --- | --- |
| `EOS.get_instance()` | Use the `IEOS` singleton directly |
| `EOS.LogicalCombineOp` | Removed, no replacement. No EOS call takes it |
| `EOS.P2P.ConnectionStatus` | `MultiplayerPeer.ConnectionStatus` (`MultiplayerPeer.CONNECTION_DISCONNECTED`, ...), returned by `EOSGMultiplayerPeer.get_connection_status()` |
| `EOS.P2P.Mode` | `EOSGMultiplayerPeer.Mode` (`EOSGMultiplayerPeer.MODE_SERVER`, ...), returned by `EOSGMultiplayerPeer.get_active_mode()` |

### Android exports

The plugin now sets up Android exports itself (see [Initialization on Android](/docs/topics/initialization#initialization-on-android)). If you added the EOS SDK to `res://android/build` by hand for an older version, delete the `res://android` folder, install the Android build template again, and set **Client ID** under **Epic Online Services** in your Android export preset.

### EOS SDK 1.20.1.2

The plugin now ships EOS SDK 1.20.1.2. Changes to existing APIs:

| Before | After |
| --- | --- |
| `selected_account_id` in the results of `EOS.Auth.AuthInterface.login` and `link_account` | Removed: the SDK no longer fills it. Use `local_user_id`, the Epic account that signed in. `HAuth` already does |
| `EOS.UI.ValidModifierMask` and `EOS.UI.KeyCombination.ValidModifierMask` were `983040` | Include the new `AltGr` modifier: `2031616` |
| `EOS.AntiCheatServer.RegisterClientOptions` had no system requirements | New `required_system_config` (`EOS.AntiCheatCommonClientSystemConfig` flags), `None` by default |

New calls: `EOS.Auth.AuthInterface.cancel_login`, `EOS.Presence.PresenceInterface.has_explicit_presence`, and in `EOS.AntiCheatClient.AntiCheatClientInterface`, `get_system_config`, `get_system_requirement_status`, `get_persistent_setting` and `set_persistent_setting`. The Ecom checkout result adds `ctc_token`, `ctc_token_type` and `catalog_region`, `EOS.Auth.LoginFlags` adds `NoInternalRetry`, and `EOS.Result` adds `EcomCheckoutCTCUnavailable`, `RoomNotFound` and `DuplicateSession`.

### Async calls return requests

Every async `EOS.*` call now returns an `EOSGRequest` instead of reporting its result through an `IEOS` signal. Await the request's `completed` signal for that call's result:

```gdscript
# Before
var opts = EOS.Friends.QueryFriendsOptions.new()
EOS.Friends.FriendsInterface.query_friends(opts)
var ret: Dictionary = await IEOS.friends_interface_query_friends_callback

# After
var opts = EOS.Friends.QueryFriendsOptions.new()
var ret: Dictionary = await EOS.Friends.FriendsInterface.query_friends(opts).completed
```

The result Dictionary is the same, except for the removed keys below. Other changes:

| Before | After |
| --- | --- |
| `IEOS.<interface>_interface_<call>_callback` signals | Removed. Use `completed` on the returned request. Notification signals (`IEOS.lobby_interface_lobby_update_received_callback`, ...) are unchanged |
| Results that are not final (`EOS.Result.OperationWillRetry`) arrived through the same signal | They arrive as the request's `progressed` signal. `completed` is emitted once, with the final result |
| `client_data` on Options and in results | Removed. Each request only reports its own result, so there is nothing to match |
| `HRequest.tag()` and `HRequest.wait_async()` | Removed with `HRequest`. Use `await call(opts).completed` |
| `success` and `pending` keys in the Auth and Connect login results | Removed. Connect to `progressed` to see a pending login, such as a PIN grant |
| `lobby_search.find()` and `session_search.find()` emitted `IEOS.lobby_search_find_callback` and `IEOS.session_search_find_callback` with the search under `lobby_search`/`session_search` | They return a request: `await lobby_search.find(user_id).completed` |
| `delete_cache()` returned a `Result` and then emitted a signal | Returns a request, completed with the error right away when the SDK rejects the call |
| `read_file()` and `write_file()` returned `EOSGFileTransferRequest` and also emitted `IEOS.*_read_file_data_callback`, `*_file_transfer_progress_callback` and `*_read_file_callback` | Only the request's `read_file_data`, `write_file_data`, `file_transfer_progress` and `completed` signals remain |
| A call made while the platform or interface was missing logged an error and never reported a result | The request completes with `EOS.Result.InvalidState` |

### Lobby native invite requests

The `lobby_interface_send_lobby_native_invite_requested_callback` Dictionary now names the native account id `target_user_native_account_id`, like the matching Sessions and Custom Invites signals and the SDK field `TargetUserNativeAccountId`. It used to be `target_native_account_id`.

### Low-level `EOS.P2P` API

The `EOS.P2P.P2PInterface` functions are now generated from the EOS SDK headers, like the other interfaces. The high-level `HP2P` API is unchanged. If you call `EOS.P2P` directly, update these calls:

| Before | After |
| --- | --- |
| `set_relay_control(relay_control)` | `set_relay_control(options)`, with an `EOS.P2P.SetRelayControlOptions` whose `relay_control` is set |
| `query_nat_type()` | Unchanged call. It now takes an optional `EOS.P2P.QueryNATTypeOptions` and returns a request |
| `get_relay_control()` returned `relay_control` as `NoRelays` on failure | `relay_control` is `null` when `result_code` is not `Success` |
| `get_nat_type()` returned `nat_type` as `Unknown` on failure | `nat_type` is `null` when `result_code` is not `Success` |
| `get_port_range()` returned `port` and `max_additional_ports_to_try`, `0` on failure | Returns `port` and `num_additional_ports_to_try`, `null` when `result_code` is not `Success` |
| `get_packet_queue_info()` returned the six queue values next to `result_code` | Returns them in a `packet_queue_info` Dictionary, `null` when `result_code` is not `Success` |

The getters also take an optional Options object, such as `EOS.P2P.GetRelayControlOptions`.
