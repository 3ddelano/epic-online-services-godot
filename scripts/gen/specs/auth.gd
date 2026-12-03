enum LoginCredentialType {
	None = -1,
	Password = 0,
	ExchangeCode = 1,
	PersistentAuth = 2,
	DeviceCode = 3,
	Developer = 4,
	RefreshToken = 5,
	AccountPortal = 6,
	ExternalAuth = 7
}

enum LoginFlags {
	None = 0,
	NoUserInterface = 1,
	NoInternalRetry = 2
}

class AuthInterface:
