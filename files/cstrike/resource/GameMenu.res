"GameMenu"
{
	"1"
	{
		"label" "#GameUI_GameMenu_AddServerToFavorite"
		"command" "AddCurrentServerToFavorite"
		"OnlyInPublicServer" "1"
		"NotIfFavorite" "1"
		"FavoriteGroup" "1"
	}
	"2"
	{
		"label" ""
		"command" ""
		"OnlyInPublicServer" "1"
		"NotIfFavorite" "1"
		"FavoriteGroup" "1"
	}
	"3"
	{
		"label" "#GameUI_GameMenu_ResumeGame"
		"command" "ResumeGame"
		"OnlyInGame" "1"
	}
	"4"
	{
		"label" "#GameUI_GameMenu_Disconnect"
		"command" "Disconnect"
		"OnlyInGame" "1"
		"notsingle" "1"
	}
	"5"
	{
		"label" "#GameUI_GameMenu_PlayerList"
		"command" "OpenPlayerListDialog"
		"OnlyInGame" "1"
		"notsingle" "1"
	}
	"8"
	{
		"label" ""
		"command" ""
		"OnlyInGame" "1"
	}
	"9"
	{
		"label" "#GameUI_GameMenu_NewGame"
		"command" "OpenCreateMultiplayerGameDialog"
	}
	"10"
	{
		"label" "#GameUI_GameMenu_FindServers"
		"command" "OpenServerBrowser"
	}
	"13"
	{
		"label" "Galeria de Demos"
		"command" "engine cl_open_gallery 1"
	}
	"11"
	{
		"label" "#GameUI_GameMenu_Options"
		"command" "OpenOptionsDialog"
	}
	"12"
	{
		"label" "#GameUI_GameMenu_Quit"
		"command" "Quit"
	}
}