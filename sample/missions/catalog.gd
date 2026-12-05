class_name MissionCatalog
extends RefCounted

const CHAPTERS := [
	{
		id = "connect", title = "Get connected", color = Color("#2f6fdf"),
		missions = [
			{id = "boot", title = "Boot the SDK", interfaces = ["Platform", "Logging", "Version"], minutes = 2, login = false},
			{id = "sign_in", title = "Sign in", interfaces = ["Auth", "Connect"], minutes = 3, login = false},
			{id = "who_am_i", title = "Who am I?", interfaces = ["UserInfo", "Connect"], minutes = 3},
		],
	},
	{
		id = "friends", title = "Friends", color = Color("#d9467a"),
		missions = [
			{id = "friends_list", title = "Find your friends", interfaces = ["Friends", "UserInfo"], minutes = 3, needs = "epic"},
			{id = "presence", title = "Set your status", interfaces = ["Presence"], minutes = 3, needs = "epic"},
			{id = "custom_invites", title = "Send a custom invite", interfaces = ["CustomInvites"], minutes = 5, players = 2},
			{id = "overlay", title = "Open the overlay", interfaces = ["UI"], minutes = 2, needs = "overlay"},
		],
	},
	{
		id = "play", title = "Play together", color = Color("#12a37f"),
		missions = [
			{id = "host_lobby", title = "Host a lobby", interfaces = ["Lobby"], minutes = 4},
			{id = "invite_join", title = "Invite and join", interfaces = ["Lobby"], minutes = 5, players = 2},
			{id = "voice", title = "Talk over voice", interfaces = ["RTC", "RTCAudio", "Lobby"], minutes = 5, players = 2},
			{id = "sessions", title = "Matchmake a session", interfaces = ["Sessions"], minutes = 6, players = 2},
			{id = "p2p", title = "Play a P2P match", interfaces = ["P2P", "EOSGMultiplayerPeer", "HMultiplayer"], minutes = 6, players = 2},
			{id = "rtc_data", title = "Send data over the room", interfaces = ["RTCData"], minutes = 4, players = 2},
		],
	},
	{
		id = "progress", title = "Progress", color = Color("#e9a019"),
		missions = [
			{id = "stats", title = "Track a stat", interfaces = ["Stats"], minutes = 3},
			{id = "achievements", title = "Unlock an achievement", interfaces = ["Achievements"], minutes = 3},
			{id = "leaderboards", title = "Climb the leaderboard", interfaces = ["Leaderboards"], minutes = 3},
			{id = "progression_snapshot", title = "Snapshot progress", interfaces = ["ProgressionSnapshot"], minutes = 3, needs = "portal"},
		],
	},
	{
		id = "save", title = "Save & content", color = Color("#7c5ce0"),
		missions = [
			{id = "player_storage", title = "Save to the cloud", interfaces = ["PlayerDataStorage"], minutes = 4},
			{id = "title_storage", title = "Download game files", interfaces = ["TitleStorage"], minutes = 3, needs = "portal"},
			{id = "mods", title = "Install a mod", interfaces = ["Mods"], minutes = 3, needs = "egs"},
		],
	},
	{
		id = "store", title = "Store", color = Color("#8a96a3"),
		missions = [
			{id = "store_catalog", title = "Browse the store", interfaces = ["Ecom"], minutes = 3, needs = "store"},
			{id = "store_checkout", title = "Buy and redeem", interfaces = ["Ecom"], minutes = 4, needs = "store"},
		],
	},
	{
		id = "safety", title = "Keep it safe", color = Color("#e5582b"),
		missions = [
			{id = "reports", title = "Report a player", interfaces = ["Reports"], minutes = 3},
			{id = "sanctions", title = "Check for bans", interfaces = ["Sanctions"], minutes = 3},
			{id = "kws", title = "Gate by age", interfaces = ["KWS"], minutes = 4, needs = "portal"},
			{id = "anticheat", title = "Protect a match", interfaces = ["AntiCheatClient", "AntiCheatServer"], minutes = 5, needs = "anticheat"},
		],
	},
	{
		id = "run", title = "Run your game", color = Color("#1aa3c8"),
		missions = [
			{id = "metrics", title = "Record a play session", interfaces = ["Metrics"], minutes = 2},
			{id = "network_status", title = "Handle going offline", interfaces = ["Platform"], minutes = 3, login = false},
		],
	},
]

const NEEDS := {
	epic = {short = "Epic account", text = "Needs a player signed in with an Epic account (Dev Auth, Account Portal or Persistent Auth). Device ID sign-ins only have a product user ID."},
	overlay = {short = "Overlay", text = "The Epic overlay only runs on Windows with the Epic Games Launcher installed, and the product must have the overlay enabled in the Developer Portal."},
	portal = {short = "Portal setup", text = "This feature must be set up for your deployment in the Epic Developer Portal first. Without that, the calls return an error that says so."},
	egs = {short = "EGS only", text = "Mods are installed through the Epic Games Store, so this only works for products published there."},
	store = {short = "Store setup", text = "The store needs offers set up for your product in the Developer Portal, and an Epic account signed in."},
	anticheat = {short = "Anti-cheat", text = "Easy Anti-Cheat needs its bootstrapper and a protected build. Without them the SDK has no anti-cheat client, so this mission checks for it and shows the code for each call."},
}


static func mission(id: String) -> Dictionary:
	for chapter in CHAPTERS:
		for m in chapter.missions:
			if m.id == id:
				return m
	return {}


static func chapter_of(id: String) -> Dictionary:
	for chapter in CHAPTERS:
		for m in chapter.missions:
			if m.id == id:
				return chapter
	return {}


static func all_ids() -> PackedStringArray:
	var ids: PackedStringArray = []
	for chapter in CHAPTERS:
		for m in chapter.missions:
			ids.append(m.id)
	return ids


static func script_path(id: String) -> String:
	return "res://missions/%s/%s.gd" % [chapter_of(id).id, id]
