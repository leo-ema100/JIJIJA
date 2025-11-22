using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }

player_data_manager:=class():

    CurrentVersion:int=0

    InitializePlayer(Player:player):void=
        if:
            not PlayerDataMap[Player]
            set PlayerDataMap[Player]=player_data{Version:=CurrentVersion}

    SaveLanguage(Player:player,Language:string):void=
        if:
            CheckSaveDataForPlayer[Player]
            SourceData:=PlayerDataMap[Player]
            set PlayerDataMap[Player] = player_data:
                Language:=Language
                MakePlayerData<constructor>(SourceData)

    SaveMyFavorites(Player:player,Favorites:favorite_scenarios):void=
        if:
            SourceData:=PlayerDataMap[Player]
            set PlayerDataMap[Player] = player_data:
                MyFavoriteScenarios:=Favorites
                MakePlayerData<constructor>(SourceData)

    GetFavoriteScenariosData(Player:player):favorite_scenarios=
        var ScenariosData:favorite_scenarios=favorite_scenarios{}
        if:
            CheckSaveDataForPlayer[Player]
            SourceData:=PlayerDataMap[Player]
            set ScenariosData = SourceData.MyFavoriteScenarios
        ScenariosData

    CheckSaveDataForPlayer(Player:player)<decides><transacts>:void=
        if(PlayerDataMap[Player]):
        else:
            set PlayerDataMap[Player] = player_data{Version:=CurrentVersion}

favorite_scenarios:=class<persistable><final>():
    FlickShot:[]string=array{}
    Tracking:[]string=array{}
    PieceControl:[]string=array{}


routine_scenarios:=class<persistable><final>():
    ScenarioInfo:[]scenario_info=array{}

scenario_info:=class<persistable><final>():
    ScenarioName:string=""
    GoalScenario:string=""
    Goal:int=0


MakeFavoriteScenariosToSave<constructor>(Info:favorites_handler):=favorite_scenarios:
    Tracking:=Info.Tracking
    FlickShot:=Info.FlickShot
    PieceControl:=Info.PieceControl


