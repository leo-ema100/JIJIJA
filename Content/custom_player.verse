using { /Verse.org/Simulation }

language_callback:=type{_(:string):void}

custom_player:=class<unique>():
    Agent:agent
    Player:player
    MainUIManager:main_ui_manager
    var Language:string=""
    PlayerService:player_service=player_service{}
    var TargetCount:int=0 #Este ira donde manejemos cuando se golpea una target xd
    
    AddTarget():void=
        set TargetCount +=10
        MainUIManager.GamePlayUI.UpdateUITarget(TargetCount)
        if(TargetCount = 20) then set TargetCount = 0

    InitPlayer()<suspends>:void=
        AwaitPlayerLanguage:=spawn{SaveLanguage()}
        PlayerService.ValidPlayerLanguage(Player)
        AwaitPlayerLanguage.Await()
        InitializePlayerUI()

    SaveLanguage()<suspends>:void=
        set Language = PlayerService.PlayerReadyEvent.Await()
        Print("Language Saved in my Custom Class {Language}", ?Duration:=6.0)
        if(PlayerMap:=PlayerDataMap[Player]):
            Print("Si no me crees mira jijijijji {PlayerMap.Language}", ?Duration:=6.0)
            
    OnLanguageChanged(NewLanguage:string):void=
        set Language = NewLanguage

    GetFavoriteScenarios():favorite_scenarios= 
        MakeFavoriteScenariosToSave(MainUIManager.Favorites)

    InitializePlayerUI():void=
        MainUIManager.InitializeUI(Agent,Language) 

    
    Qt():void=
        Print("Mandando la señal", ?Duration:=6.0)
        MainUIManager.GamePlayUI.PauseEvent.Signal()
        

    