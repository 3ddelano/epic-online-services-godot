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
| `Token_Not_Account` | 7 |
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
| `MissingParameters_DEPRECATED` | 25 |
| `InvalidSandboxId` | 26 |
| `TimedOut` | 27 |
| `PartialResult` | 28 |
| `Missing_Role` | 29 |
| `Missing_Feature` | 30 |
| `Invalid_Sandbox` | 31 |
| `Invalid_Deployment` | 32 |
| `Invalid_Product` | 33 |
| `Invalid_ProductUserID` | 34 |
| `ServiceFailure` | 35 |
| `CacheDirectoryMissing` | 36 |
| `CacheDirectoryInvalid` | 37 |
| `InvalidState` | 38 |
| `RequestInProgress` | 39 |
| `ApplicationSuspended` | 40 |
| `NetworkDisconnected` | 41 |
| `InsufficientOutputBuffer` | 42 |
| `ClientPolicyMissingAction` | 43 |
| `Auth_AccountLocked` | 1001 |
| `Auth_AccountLockedForUpdate` | 1002 |
| `Auth_InvalidRefreshToken` | 1003 |
| `Auth_InvalidToken` | 1004 |
| `Auth_AuthenticationFailure` | 1005 |
| `Auth_InvalidPlatformToken` | 1006 |
| `Auth_WrongAccount` | 1007 |
| `Auth_WrongClient` | 1008 |
| `Auth_FullAccountRequired` | 1009 |
| `Auth_HeadlessAccountRequired` | 1010 |
| `Auth_PasswordResetRequired` | 1011 |
| `Auth_PasswordCannotBeReused` | 1012 |
| `Auth_Expired` | 1013 |
| `Auth_ScopeConsentRequired` | 1014 |
| `Auth_ApplicationNotFound` | 1015 |
| `Auth_ScopeNotFound` | 1016 |
| `Auth_AccountFeatureRestricted` | 1017 |
| `Auth_AccountPortalLoadError` | 1018 |
| `Auth_CorrectiveActionRequired` | 1019 |
| `Auth_PinGrantCode` | 1020 |
| `Auth_PinGrantExpired` | 1021 |
| `Auth_PinGrantPending` | 1022 |
| `Auth_ExternalAuthNotLinked` | 1030 |
| `Auth_ExternalAuthRevoked` | 1032 |
| `Auth_ExternalAuthInvalid` | 1033 |
| `Auth_ExternalAuthRestricted` | 1034 |
| `Auth_ExternalAuthCannotLogin` | 1035 |
| `Auth_ExternalAuthExpired` | 1036 |
| `Auth_ExternalAuthIsLastLoginType` | 1037 |
| `Auth_ExchangeCodeNotFound` | 1040 |
| `Auth_OriginatingExchangeCodeSessionExpired` | 1041 |
| `Auth_AccountNotActive` | 1050 |
| `Auth_MFARequired` | 1060 |
| `Auth_ParentalControls` | 1070 |
| `Auth_NoRealId` | 1080 |
| `Auth_UserInterfaceRequired` | 1090 |
| `Friends_InviteAwaitingAcceptance` | 2000 |
| `Friends_NoInvitation` | 2001 |
| `Friends_AlreadyFriends` | 2003 |
| `Friends_NotFriends` | 2004 |
| `Friends_TargetUserTooManyInvites` | 2005 |
| `Friends_LocalUserTooManyInvites` | 2006 |
| `Friends_TargetUserFriendLimitExceeded` | 2007 |
| `Friends_LocalUserFriendLimitExceeded` | 2008 |
| `Presence_DataInvalid` | 3000 |
| `Presence_DataLengthInvalid` | 3001 |
| `Presence_DataKeyInvalid` | 3002 |
| `Presence_DataKeyLengthInvalid` | 3003 |
| `Presence_DataValueInvalid` | 3004 |
| `Presence_DataValueLengthInvalid` | 3005 |
| `Presence_RichTextInvalid` | 3006 |
| `Presence_RichTextLengthInvalid` | 3007 |
| `Presence_StatusInvalid` | 3008 |
| `Presence_RichTextNotSupported` | 3009 |
| `Presence_TemplateNotSupported` | 3010 |
| `Presence_TemplateIdInvalid` | 3011 |
| `Presence_TemplateTypeInvalid` | 3012 |
| `Presence_TemplateKeyInvalid` | 3013 |
| `Presence_TemplateValueInvalid` | 3014 |
| `Presence_TemplateNotFound` | 3015 |
| `Presence_TemplateInvalidVariableInput` | 3016 |
| `Presence_TemplateLocalizationServerError` | 3017 |
| `Presence_TemplateUnknownError` | 3018 |
| `Ecom_EntitlementStale` | 4000 |
| `Ecom_CatalogOfferStale` | 4001 |
| `Ecom_CatalogItemStale` | 4002 |
| `Ecom_CatalogOfferPriceInvalid` | 4003 |
| `Ecom_CheckoutLoadError` | 4004 |
| `Ecom_PurchaseProcessing` | 4005 |
| `Ecom_CatalogOfferInvalid` | 4006 |
| `Ecom_CheckoutCTCUnavailable` | 4007 |
| `Sessions_SessionInProgress` | 5000 |
| `Sessions_TooManyPlayers` | 5001 |
| `Sessions_NoPermission` | 5002 |
| `Sessions_SessionAlreadyExists` | 5003 |
| `Sessions_InvalidLock` | 5004 |
| `Sessions_InvalidSession` | 5005 |
| `Sessions_SandboxNotAllowed` | 5006 |
| `Sessions_InviteFailed` | 5007 |
| `Sessions_InviteNotFound` | 5008 |
| `Sessions_UpsertNotAllowed` | 5009 |
| `Sessions_AggregationFailed` | 5010 |
| `Sessions_HostAtCapacity` | 5011 |
| `Sessions_SandboxAtCapacity` | 5012 |
| `Sessions_SessionNotAnonymous` | 5013 |
| `Sessions_OutOfSync` | 5014 |
| `Sessions_TooManyInvites` | 5015 |
| `Sessions_PresenceSessionExists` | 5016 |
| `Sessions_DeploymentAtCapacity` | 5017 |
| `Sessions_NotAllowed` | 5018 |
| `Sessions_PlayerSanctioned` | 5019 |
| `PlayerDataStorage_FilenameInvalid` | 6000 |
| `PlayerDataStorage_FilenameLengthInvalid` | 6001 |
| `PlayerDataStorage_FilenameInvalidChars` | 6002 |
| `PlayerDataStorage_FileSizeTooLarge` | 6003 |
| `PlayerDataStorage_FileSizeInvalid` | 6004 |
| `PlayerDataStorage_FileHandleInvalid` | 6005 |
| `PlayerDataStorage_DataInvalid` | 6006 |
| `PlayerDataStorage_DataLengthInvalid` | 6007 |
| `PlayerDataStorage_StartIndexInvalid` | 6008 |
| `PlayerDataStorage_RequestInProgress` | 6009 |
| `PlayerDataStorage_UserThrottled` | 6010 |
| `PlayerDataStorage_EncryptionKeyNotSet` | 6011 |
| `PlayerDataStorage_UserErrorFromDataCallback` | 6012 |
| `PlayerDataStorage_FileHeaderHasNewerVersion` | 6013 |
| `PlayerDataStorage_FileCorrupted` | 6014 |
| `Connect_ExternalTokenValidationFailed` | 7000 |
| `Connect_UserAlreadyExists` | 7001 |
| `Connect_AuthExpired` | 7002 |
| `Connect_InvalidToken` | 7003 |
| `Connect_UnsupportedTokenType` | 7004 |
| `Connect_LinkAccountFailed` | 7005 |
| `Connect_ExternalServiceUnavailable` | 7006 |
| `Connect_ExternalServiceConfigurationFailure` | 7007 |
| `Connect_LinkAccountFailedMissingNintendoIdAccount_DEPRECATED` | 7008 |
| `UI_SocialOverlayLoadError` | 8000 |
| `UI_InconsistentVirtualMemoryFunctions` | 8001 |
| `Lobby_NotOwner` | 9000 |
| `Lobby_InvalidLock` | 9001 |
| `Lobby_LobbyAlreadyExists` | 9002 |
| `Lobby_SessionInProgress` | 9003 |
| `Lobby_TooManyPlayers` | 9004 |
| `Lobby_NoPermission` | 9005 |
| `Lobby_InvalidSession` | 9006 |
| `Lobby_SandboxNotAllowed` | 9007 |
| `Lobby_InviteFailed` | 9008 |
| `Lobby_InviteNotFound` | 9009 |
| `Lobby_UpsertNotAllowed` | 9010 |
| `Lobby_AggregationFailed` | 9011 |
| `Lobby_HostAtCapacity` | 9012 |
| `Lobby_SandboxAtCapacity` | 9013 |
| `Lobby_TooManyInvites` | 9014 |
| `Lobby_DeploymentAtCapacity` | 9015 |
| `Lobby_NotAllowed` | 9016 |
| `Lobby_MemberUpdateOnly` | 9017 |
| `Lobby_PresenceLobbyExists` | 9018 |
| `Lobby_VoiceNotEnabled` | 9019 |
| `Lobby_PlatformNotAllowed` | 9020 |
| `TitleStorage_UserErrorFromDataCallback` | 10000 |
| `TitleStorage_EncryptionKeyNotSet` | 10001 |
| `TitleStorage_FileCorrupted` | 10002 |
| `TitleStorage_FileHeaderHasNewerVersion` | 10003 |
| `Mods_ModSdkProcessIsAlreadyRunning` | 11000 |
| `Mods_ModSdkCommandIsEmpty` | 11001 |
| `Mods_ModSdkProcessCreationFailed` | 11002 |
| `Mods_CriticalError` | 11003 |
| `Mods_ToolInternalError` | 11004 |
| `Mods_IPCFailure` | 11005 |
| `Mods_InvalidIPCResponse` | 11006 |
| `Mods_URILaunchFailure` | 11007 |
| `Mods_ModIsNotInstalled` | 11008 |
| `Mods_UserDoesNotOwnTheGame` | 11009 |
| `Mods_OfferRequestByIdInvalidResult` | 11010 |
| `Mods_CouldNotFindOffer` | 11011 |
| `Mods_OfferRequestByIdFailure` | 11012 |
| `Mods_PurchaseFailure` | 11013 |
| `Mods_InvalidGameInstallInfo` | 11014 |
| `Mods_CannotGetManifestLocation` | 11015 |
| `Mods_UnsupportedOS` | 11016 |
| `AntiCheat_ClientProtectionNotAvailable` | 12000 |
| `AntiCheat_InvalidMode` | 12001 |
| `AntiCheat_ClientProductIdMismatch` | 12002 |
| `AntiCheat_ClientSandboxIdMismatch` | 12003 |
| `AntiCheat_ProtectMessageSessionKeyRequired` | 12004 |
| `AntiCheat_ProtectMessageValidationFailed` | 12005 |
| `AntiCheat_ProtectMessageInitializationFailed` | 12006 |
| `AntiCheat_PeerAlreadyRegistered` | 12007 |
| `AntiCheat_PeerNotFound` | 12008 |
| `AntiCheat_PeerNotProtected` | 12009 |
| `AntiCheat_ClientDeploymentIdMismatch` | 12010 |
| `AntiCheat_DeviceIdAuthIsNotSupported` | 12011 |
| `RTC_TooManyParticipants` | 13000 |
| `RTC_RoomAlreadyExists` | 13001 |
| `RTC_UserKicked` | 13002 |
| `RTC_UserBanned` | 13003 |
| `RTC_RoomWasLeft` | 13004 |
| `RTC_ReconnectionTimegateExpired` | 13005 |
| `RTC_ShutdownInvoked` | 13006 |
| `RTC_UserIsInBlocklist` | 13007 |
| `RTC_AllocationFailed` | 13009 |
| `RTC_VoiceModerationModeMismatch` | 13010 |
| `RTC_EmptyRecord` | 13011 |
| `RTC_RoomOptionsMismatch` | 13012 |
| `RTC_RoomNotFound` | 13014 |
| `RTC_DuplicateSession` | 13015 |
| `ProgressionSnapshot_SnapshotIdUnavailable` | 14000 |
| `KWS_ParentEmailMissing` | 15000 |
| `KWS_UserGraduated` | 15001 |
| `Android_JavaVMNotStored` | 17000 |
| `Android_ReservedMustReferenceLocalVM` | 17001 |
| `Android_ReservedMustBeNull` | 17002 |
| `Permission_RequiredPatchAvailable` | 18000 |
| `Permission_RequiredSystemUpdate` | 18001 |
| `Permission_AgeRestrictionFailure` | 18002 |
| `Permission_AccountTypeFailure` | 18003 |
| `Permission_ChatRestriction` | 18004 |
| `Permission_UGCRestriction` | 18005 |
| `Permission_OnlinePlayRestricted` | 18006 |
| `DesktopCrossplay_ApplicationNotBootstrapped` | 19000 |
| `DesktopCrossplay_ServiceNotInstalled` | 19001 |
| `DesktopCrossplay_ServiceStartFailed` | 19002 |
| `DesktopCrossplay_ServiceNotRunning` | 19003 |
| `CustomInvites_InviteFailed` | 20000 |
| `UserInfo_BestDisplayNameIndeterminate` | 22000 |
| `ConsoleInit_OnNetworkRequestedDeprecatedCallbackNotSet` | 23000 |
| `ConsoleInit_CacheStorage_SizeKBNotMultipleOf16` | 23001 |
| `ConsoleInit_CacheStorage_SizeKBBelowMinimumSize` | 23002 |
| `ConsoleInit_CacheStorage_SizeKBExceedsMaximumSize` | 23003 |
| `ConsoleInit_CacheStorage_IndexOutOfRangeRange` | 23004 |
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
| `ALL_CATEGORIES` | 2147483647 |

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
