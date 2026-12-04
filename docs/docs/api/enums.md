---
title: Shared enums
---

# Shared enums

Enums used by several interfaces, generated from `scripts/gen/enums.toml`. SDK enums link to Epic's API reference.

## Top level

GDScript: `EOS.<Enum>`. C#: `EOSG.<Enum>`.

### Result

SDK: [EOS_EResult](https://dev.epicgames.com/docs/api-ref/enums/eos-e-result)

| Name | Value |
| --- | --- |
| `Success` | 0 |
| `NoConnection` | 1 |
| `InvalidCredentials` | 2 |
| `InvalidUser` | 3 |
| `InvalidAuth` | 4 |
| `AccessDenied` | 5 |
| `MissingPermissions` | 6 |
| `TokenNotAccount` | 7 |
| `TooManyRequests` | 8 |
| `AlreadyPending` | 9 |
| `InvalidParameters` | 10 |
| `InvalidRequest` | 11 |
| `UnrecognizedResponse` | 12 |
| `IncompatibleVersion` | 13 |
| `NotConfigured` | 14 |
| `AlreadyConfigured` | 15 |
| `NotImplemented` | 16 |
| `Canceled` | 17 |
| `NotFound` | 18 |
| `OperationWillRetry` | 19 |
| `NoChange` | 20 |
| `VersionMismatch` | 21 |
| `LimitExceeded` | 22 |
| `Disabled` | 23 |
| `DuplicateNotAllowed` | 24 |
| `MissingParametersDeprecated` | 25 |
| `InvalidSandboxId` | 26 |
| `TimedOut` | 27 |
| `PartialResult` | 28 |
| `MissingRole` | 29 |
| `MissingFeature` | 30 |
| `InvalidSandbox` | 31 |
| `InvalidDeployment` | 32 |
| `InvalidProduct` | 33 |
| `InvalidProductUserID` | 34 |
| `ServiceFailure` | 35 |
| `CacheDirectoryMissing` | 36 |
| `CacheDirectoryInvalid` | 37 |
| `InvalidState` | 38 |
| `RequestInProgress` | 39 |
| `ApplicationSuspended` | 40 |
| `NetworkDisconnected` | 41 |
| `InsufficientOutputBuffer` | 42 |
| `ClientPolicyMissingAction` | 43 |
| `AuthAccountLocked` | 1001 |
| `AuthAccountLockedForUpdate` | 1002 |
| `AuthInvalidRefreshToken` | 1003 |
| `AuthInvalidToken` | 1004 |
| `AuthAuthenticationFailure` | 1005 |
| `AuthInvalidPlatformToken` | 1006 |
| `AuthWrongAccount` | 1007 |
| `AuthWrongClient` | 1008 |
| `AuthFullAccountRequired` | 1009 |
| `AuthHeadlessAccountRequired` | 1010 |
| `AuthPasswordResetRequired` | 1011 |
| `AuthPasswordCannotBeReused` | 1012 |
| `AuthExpired` | 1013 |
| `AuthScopeConsentRequired` | 1014 |
| `AuthApplicationNotFound` | 1015 |
| `AuthScopeNotFound` | 1016 |
| `AuthAccountFeatureRestricted` | 1017 |
| `AuthAccountPortalLoadError` | 1018 |
| `AuthCorrectiveActionRequired` | 1019 |
| `AuthPinGrantCode` | 1020 |
| `AuthPinGrantExpired` | 1021 |
| `AuthPinGrantPending` | 1022 |
| `AuthExternalAuthNotLinked` | 1030 |
| `AuthExternalAuthRevoked` | 1032 |
| `AuthExternalAuthInvalid` | 1033 |
| `AuthExternalAuthRestricted` | 1034 |
| `AuthExternalAuthCannotLogin` | 1035 |
| `AuthExternalAuthExpired` | 1036 |
| `AuthExternalAuthIsLastLoginType` | 1037 |
| `AuthExchangeCodeNotFound` | 1040 |
| `AuthOriginatingExchangeCodeSessionExpired` | 1041 |
| `AuthAccountNotActive` | 1050 |
| `AuthMFARequired` | 1060 |
| `AuthParentalControls` | 1070 |
| `AuthNoRealId` | 1080 |
| `AuthUserInterfaceRequired` | 1090 |
| `FriendsInviteAwaitingAcceptance` | 2000 |
| `FriendsNoInvitation` | 2001 |
| `FriendsAlreadyFriends` | 2003 |
| `FriendsNotFriends` | 2004 |
| `FriendsTargetUserTooManyInvites` | 2005 |
| `FriendsLocalUserTooManyInvites` | 2006 |
| `FriendsTargetUserFriendLimitExceeded` | 2007 |
| `FriendsLocalUserFriendLimitExceeded` | 2008 |
| `PresenceDataInvalid` | 3000 |
| `PresenceDataLengthInvalid` | 3001 |
| `PresenceDataKeyInvalid` | 3002 |
| `PresenceDataKeyLengthInvalid` | 3003 |
| `PresenceDataValueInvalid` | 3004 |
| `PresenceDataValueLengthInvalid` | 3005 |
| `PresenceRichTextInvalid` | 3006 |
| `PresenceRichTextLengthInvalid` | 3007 |
| `PresenceStatusInvalid` | 3008 |
| `PresenceRichTextNotSupported` | 3009 |
| `PresenceTemplateNotSupported` | 3010 |
| `PresenceTemplateIdInvalid` | 3011 |
| `PresenceTemplateTypeInvalid` | 3012 |
| `PresenceTemplateKeyInvalid` | 3013 |
| `PresenceTemplateValueInvalid` | 3014 |
| `PresenceTemplateNotFound` | 3015 |
| `PresenceTemplateInvalidVariableInput` | 3016 |
| `PresenceTemplateLocalizationServerError` | 3017 |
| `PresenceTemplateUnknownError` | 3018 |
| `EcomEntitlementStale` | 4000 |
| `EcomCatalogOfferStale` | 4001 |
| `EcomCatalogItemStale` | 4002 |
| `EcomCatalogOfferPriceInvalid` | 4003 |
| `EcomCheckoutLoadError` | 4004 |
| `EcomPurchaseProcessing` | 4005 |
| `EcomCatalogOfferInvalid` | 4006 |
| `EcomCheckoutCTCUnavailable` | 4007 |
| `SessionsSessionInProgress` | 5000 |
| `SessionsTooManyPlayers` | 5001 |
| `SessionsNoPermission` | 5002 |
| `SessionsSessionAlreadyExists` | 5003 |
| `SessionsInvalidLock` | 5004 |
| `SessionsInvalidSession` | 5005 |
| `SessionsSandboxNotAllowed` | 5006 |
| `SessionsInviteFailed` | 5007 |
| `SessionsInviteNotFound` | 5008 |
| `SessionsUpsertNotAllowed` | 5009 |
| `SessionsAggregationFailed` | 5010 |
| `SessionsHostAtCapacity` | 5011 |
| `SessionsSandboxAtCapacity` | 5012 |
| `SessionsSessionNotAnonymous` | 5013 |
| `SessionsOutOfSync` | 5014 |
| `SessionsTooManyInvites` | 5015 |
| `SessionsPresenceSessionExists` | 5016 |
| `SessionsDeploymentAtCapacity` | 5017 |
| `SessionsNotAllowed` | 5018 |
| `SessionsPlayerSanctioned` | 5019 |
| `PlayerDataStorageFilenameInvalid` | 6000 |
| `PlayerDataStorageFilenameLengthInvalid` | 6001 |
| `PlayerDataStorageFilenameInvalidChars` | 6002 |
| `PlayerDataStorageFileSizeTooLarge` | 6003 |
| `PlayerDataStorageFileSizeInvalid` | 6004 |
| `PlayerDataStorageFileHandleInvalid` | 6005 |
| `PlayerDataStorageDataInvalid` | 6006 |
| `PlayerDataStorageDataLengthInvalid` | 6007 |
| `PlayerDataStorageStartIndexInvalid` | 6008 |
| `PlayerDataStorageRequestInProgress` | 6009 |
| `PlayerDataStorageUserThrottled` | 6010 |
| `PlayerDataStorageEncryptionKeyNotSet` | 6011 |
| `PlayerDataStorageUserErrorFromDataCallback` | 6012 |
| `PlayerDataStorageFileHeaderHasNewerVersion` | 6013 |
| `PlayerDataStorageFileCorrupted` | 6014 |
| `ConnectExternalTokenValidationFailed` | 7000 |
| `ConnectUserAlreadyExists` | 7001 |
| `ConnectAuthExpired` | 7002 |
| `ConnectInvalidToken` | 7003 |
| `ConnectUnsupportedTokenType` | 7004 |
| `ConnectLinkAccountFailed` | 7005 |
| `ConnectExternalServiceUnavailable` | 7006 |
| `ConnectExternalServiceConfigurationFailure` | 7007 |
| `ConnectLinkAccountFailedMissingNintendoIdAccountDeprecated` | 7008 |
| `UISocialOverlayLoadError` | 8000 |
| `UIInconsistentVirtualMemoryFunctions` | 8001 |
| `LobbyNotOwner` | 9000 |
| `LobbyInvalidLock` | 9001 |
| `LobbyLobbyAlreadyExists` | 9002 |
| `LobbySessionInProgress` | 9003 |
| `LobbyTooManyPlayers` | 9004 |
| `LobbyNoPermission` | 9005 |
| `LobbyInvalidSession` | 9006 |
| `LobbySandboxNotAllowed` | 9007 |
| `LobbyInviteFailed` | 9008 |
| `LobbyInviteNotFound` | 9009 |
| `LobbyUpsertNotAllowed` | 9010 |
| `LobbyAggregationFailed` | 9011 |
| `LobbyHostAtCapacity` | 9012 |
| `LobbySandboxAtCapacity` | 9013 |
| `LobbyTooManyInvites` | 9014 |
| `LobbyDeploymentAtCapacity` | 9015 |
| `LobbyNotAllowed` | 9016 |
| `LobbyMemberUpdateOnly` | 9017 |
| `LobbyPresenceLobbyExists` | 9018 |
| `LobbyVoiceNotEnabled` | 9019 |
| `LobbyPlatformNotAllowed` | 9020 |
| `TitleStorageUserErrorFromDataCallback` | 10000 |
| `TitleStorageEncryptionKeyNotSet` | 10001 |
| `TitleStorageFileCorrupted` | 10002 |
| `TitleStorageFileHeaderHasNewerVersion` | 10003 |
| `ModsModSdkProcessIsAlreadyRunning` | 11000 |
| `ModsModSdkCommandIsEmpty` | 11001 |
| `ModsModSdkProcessCreationFailed` | 11002 |
| `ModsCriticalError` | 11003 |
| `ModsToolInternalError` | 11004 |
| `ModsIPCFailure` | 11005 |
| `ModsInvalidIPCResponse` | 11006 |
| `ModsURILaunchFailure` | 11007 |
| `ModsModIsNotInstalled` | 11008 |
| `ModsUserDoesNotOwnTheGame` | 11009 |
| `ModsOfferRequestByIdInvalidResult` | 11010 |
| `ModsCouldNotFindOffer` | 11011 |
| `ModsOfferRequestByIdFailure` | 11012 |
| `ModsPurchaseFailure` | 11013 |
| `ModsInvalidGameInstallInfo` | 11014 |
| `ModsCannotGetManifestLocation` | 11015 |
| `ModsUnsupportedOS` | 11016 |
| `AntiCheatClientProtectionNotAvailable` | 12000 |
| `AntiCheatInvalidMode` | 12001 |
| `AntiCheatClientProductIdMismatch` | 12002 |
| `AntiCheatClientSandboxIdMismatch` | 12003 |
| `AntiCheatProtectMessageSessionKeyRequired` | 12004 |
| `AntiCheatProtectMessageValidationFailed` | 12005 |
| `AntiCheatProtectMessageInitializationFailed` | 12006 |
| `AntiCheatPeerAlreadyRegistered` | 12007 |
| `AntiCheatPeerNotFound` | 12008 |
| `AntiCheatPeerNotProtected` | 12009 |
| `AntiCheatClientDeploymentIdMismatch` | 12010 |
| `AntiCheatDeviceIdAuthIsNotSupported` | 12011 |
| `RTCTooManyParticipants` | 13000 |
| `RTCRoomAlreadyExists` | 13001 |
| `RTCUserKicked` | 13002 |
| `RTCUserBanned` | 13003 |
| `RTCRoomWasLeft` | 13004 |
| `RTCReconnectionTimegateExpired` | 13005 |
| `RTCShutdownInvoked` | 13006 |
| `RTCUserIsInBlocklist` | 13007 |
| `RTCAllocationFailed` | 13009 |
| `RTCVoiceModerationModeMismatch` | 13010 |
| `RTCEmptyRecord` | 13011 |
| `RTCRoomOptionsMismatch` | 13012 |
| `RTCRoomNotFound` | 13014 |
| `RTCDuplicateSession` | 13015 |
| `ProgressionSnapshotSnapshotIdUnavailable` | 14000 |
| `KWSParentEmailMissing` | 15000 |
| `KWSUserGraduated` | 15001 |
| `AndroidJavaVMNotStored` | 17000 |
| `AndroidReservedMustReferenceLocalVM` | 17001 |
| `AndroidReservedMustBeNull` | 17002 |
| `PermissionRequiredPatchAvailable` | 18000 |
| `PermissionRequiredSystemUpdate` | 18001 |
| `PermissionAgeRestrictionFailure` | 18002 |
| `PermissionAccountTypeFailure` | 18003 |
| `PermissionChatRestriction` | 18004 |
| `PermissionUGCRestriction` | 18005 |
| `PermissionOnlinePlayRestricted` | 18006 |
| `DesktopCrossplayApplicationNotBootstrapped` | 19000 |
| `DesktopCrossplayServiceNotInstalled` | 19001 |
| `DesktopCrossplayServiceStartFailed` | 19002 |
| `DesktopCrossplayServiceNotRunning` | 19003 |
| `CustomInvitesInviteFailed` | 20000 |
| `UserInfoBestDisplayNameIndeterminate` | 22000 |
| `ConsoleInitOnNetworkRequestedDeprecatedCallbackNotSet` | 23000 |
| `ConsoleInitCacheStorageSizeKBNotMultipleOf16` | 23001 |
| `ConsoleInitCacheStorageSizeKBBelowMinimumSize` | 23002 |
| `ConsoleInitCacheStorageSizeKBExceedsMaximumSize` | 23003 |
| `ConsoleInitCacheStorageIndexOutOfRangeRange` | 23004 |
| `UnexpectedError` | 2147483647 |

### ExternalAccountType

SDK: [EOS_EExternalAccountType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-external-account-type)

| Name | Value |
| --- | --- |
| `Epic` | 0 |
| `Steam` | 1 |
| `Psn` | 2 |
| `Xbl` | 3 |
| `Discord` | 4 |
| `Gog` | 5 |
| `Nintendo` | 6 |
| `Uplay` | 7 |
| `Openid` | 8 |
| `Apple` | 9 |
| `Google` | 10 |
| `Oculus` | 11 |
| `Itchio` | 12 |
| `Amazon` | 13 |
| `Viveport` | 14 |

### ExternalCredentialType

SDK: [EOS_EExternalCredentialType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-external-credential-type)

| Name | Value |
| --- | --- |
| `Epic` | 0 |
| `SteamAppTicket` | 1 |
| `PsnIdToken` | 2 |
| `XblXstsToken` | 3 |
| `DiscordAccessToken` | 4 |
| `GogSessionTicket` | 5 |
| `NintendoIdToken` | 6 |
| `NintendoNsaIdToken` | 7 |
| `UplayAccessToken` | 8 |
| `OpenidAccessToken` | 9 |
| `DeviceidAccessToken` | 10 |
| `AppleIdToken` | 11 |
| `GoogleIdToken` | 12 |
| `OculusUseridNonce` | 13 |
| `ItchioJwt` | 14 |
| `ItchioKey` | 15 |
| `EpicIdToken` | 16 |
| `AmazonAccessToken` | 17 |
| `SteamSessionTicket` | 18 |
| `ViveportUserToken` | 19 |

### OnlinePlatformType

SDK: `EOS_OnlinePlatformType` and the `EOS_OPT_*` defines

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `Epic` | 100 |
| `PSN` | 1000 |
| `Nintendo` | 2000 |
| `XBL` | 3000 |
| `Steam` | 4000 |

### LoginStatus

SDK: [EOS_ELoginStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-login-status)

| Name | Value |
| --- | --- |
| `NotLoggedIn` | 0 |
| `UsingLocalProfile` | 1 |
| `LoggedIn` | 2 |

### AttributeType

SDK: [EOS_EAttributeType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-attribute-type)

| Name | Value |
| --- | --- |
| `Boolean` | 0 |
| `Int64` | 1 |
| `Double` | 2 |
| `String` | 3 |

### AntiCheatCommonClientType

SDK: [EOS_EAntiCheatCommonClientType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-type)

| Name | Value |
| --- | --- |
| `ProtectedClient` | 0 |
| `UnprotectedClient` | 1 |
| `AIBot` | 2 |

### AntiCheatCommonGameRoundCompetitionType

SDK: [EOS_EAntiCheatCommonGameRoundCompetitionType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-game-round-competition-type)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Casual` | 1 |
| `Ranked` | 2 |
| `Competitive` | 3 |

### AntiCheatCommonClientPlatform

SDK: [EOS_EAntiCheatCommonClientPlatform](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-platform)

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `Windows` | 1 |
| `Mac` | 2 |
| `Linux` | 3 |
| `Xbox` | 4 |
| `PlayStation` | 5 |
| `Nintendo` | 6 |
| `iOS` | 7 |
| `Android` | 8 |

### AntiCheatCommonClientAction

SDK: [EOS_EAntiCheatCommonClientAction](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-action)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `RemovePlayer` | 1 |

### AntiCheatCommonClientActionReason

SDK: [EOS_EAntiCheatCommonClientActionReason](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-action-reason)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `InternalError` | 1 |
| `InvalidMessage` | 2 |
| `AuthenticationFailed` | 3 |
| `NullClient` | 4 |
| `HeartbeatTimeout` | 5 |
| `ClientViolation` | 6 |
| `BackendViolation` | 7 |
| `TemporaryCooldown` | 8 |
| `TemporaryBanned` | 9 |
| `PermanentBanned` | 10 |

### AntiCheatCommonClientAuthStatus

SDK: [EOS_EAntiCheatCommonClientAuthStatus](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-auth-status)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `LocalAuthComplete` | 1 |
| `RemoteAuthComplete` | 2 |

### AntiCheatCommonClientSystemConfig

SDK: [EOS_EAntiCheatCommonClientSystemConfig](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-system-config)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `CryptoProcessor` | 1 |
| `SecureBoot` | 2 |
| `KernelCodeIntegrity` | 4 |
| `IOMMU` | 8 |
| `StableOSVersion` | 16 |
| `StrictInjectionPolicy` | 32 |
| `SecureFirmware` | 64 |
| `DmaRemapping` | 128 |
| `NoOutdatedOS` | 256 |

### AntiCheatCommonClientFlags

SDK: [EOS_EAntiCheatCommonClientFlags](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-flags)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Admin` | 1 |

### AntiCheatCommonClientInput

SDK: [EOS_EAntiCheatCommonClientInput](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-client-input)

| Name | Value |
| --- | --- |
| `Unknown` | 0 |
| `MouseKeyboard` | 1 |
| `Gamepad` | 2 |
| `TouchInput` | 3 |

### AntiCheatCommonEventType

SDK: [EOS_EAntiCheatCommonEventType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-event-type)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `GameEvent` | 1 |
| `PlayerEvent` | 2 |

### AntiCheatCommonEventParamType

SDK: [EOS_EAntiCheatCommonEventParamType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-event-param-type)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `ClientHandle` | 1 |
| `String` | 2 |
| `UInt32` | 3 |
| `Int32` | 4 |
| `UInt64` | 5 |
| `Int64` | 6 |
| `Vector3f` | 7 |
| `Quat` | 8 |
| `Float` | 9 |

### AntiCheatCommonPlayerMovementState

SDK: [EOS_EAntiCheatCommonPlayerMovementState](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-player-movement-state)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Crouching` | 1 |
| `Prone` | 2 |
| `Mounted` | 3 |
| `Swimming` | 4 |
| `Falling` | 5 |
| `Flying` | 6 |
| `OnLadder` | 7 |

### AntiCheatCommonPlayerTakeDamageSource

SDK: [EOS_EAntiCheatCommonPlayerTakeDamageSource](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-player-take-damage-source)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Player` | 1 |
| `NonPlayerCharacter` | 2 |
| `World` | 3 |

### AntiCheatCommonPlayerTakeDamageType

SDK: [EOS_EAntiCheatCommonPlayerTakeDamageType](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-player-take-damage-type)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `PointDamage` | 1 |
| `RadialDamage` | 2 |
| `DamageOverTime` | 3 |

### AntiCheatCommonPlayerTakeDamageResult

SDK: [EOS_EAntiCheatCommonPlayerTakeDamageResult](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-common-player-take-damage-result)

| Name | Value |
| --- | --- |
| `None` | 0 |
| `Downed_DEPRECATED` | 1 |
| `Eliminated_DEPRECATED` | 2 |
| `NormalToDowned` | 3 |
| `NormalToEliminated` | 4 |
| `DownedToEliminated` | 5 |

### AntiCheatClientMode

SDK: [EOS_EAntiCheatClientMode](https://dev.epicgames.com/docs/api-ref/enums/eos-e-anti-cheat-client-mode)

| Name | Value |
| --- | --- |
| `Invalid` | 0 |
| `ClientServer` | 1 |
| `PeerToPeer` | 2 |

## Logging

GDScript: `EOS.Logging.<Enum>`. C#: `EOSG.Logging.<Enum>`.

### LogCategory

SDK: [EOS_ELogCategory](https://dev.epicgames.com/docs/api-ref/enums/eos-e-log-category)

| Name | Value |
| --- | --- |
| `Core` | 0 |
| `Auth` | 1 |
| `Friends` | 2 |
| `Presence` | 3 |
| `UserInfo` | 4 |
| `HttpSerialization` | 5 |
| `Ecom` | 6 |
| `P2P` | 7 |
| `Sessions` | 8 |
| `RateLimiter` | 9 |
| `PlayerDataStorage` | 10 |
| `Analytics` | 11 |
| `Messaging` | 12 |
| `Connect` | 13 |
| `Overlay` | 14 |
| `Achievements` | 15 |
| `Stats` | 16 |
| `UI` | 17 |
| `Lobby` | 18 |
| `Leaderboards` | 19 |
| `Keychain` | 20 |
| `IntegratedPlatform` | 21 |
| `TitleStorage` | 22 |
| `Mods` | 23 |
| `AntiCheat` | 24 |
| `Reports` | 25 |
| `Sanctions` | 26 |
| `ProgressionSnapshots` | 27 |
| `KWS` | 28 |
| `RTC` | 29 |
| `RTCAdmin` | 30 |
| `CustomInvites` | 31 |
| `HTTP` | 41 |
| `AllCategories` | 2147483647 |

### LogLevel

SDK: [EOS_ELogLevel](https://dev.epicgames.com/docs/api-ref/enums/eos-e-log-level)

| Name | Value |
| --- | --- |
| `Off` | 0 |
| `Fatal` | 100 |
| `Error` | 200 |
| `Warning` | 300 |
| `Info` | 400 |
| `Verbose` | 500 |
| `VeryVerbose` | 600 |
