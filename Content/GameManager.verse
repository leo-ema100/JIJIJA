using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Characters }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Concurrency }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Random }
using {player_module.ui_module} 
using {player_module.debug_draw_module} 
using { /Verse.org/Colors/NamedColors }

propman_event_handler := class():
    Indice:int
    Target:creative_prop

    GameManagerDevice : GameManager
    Obj:target_manager
 
    OnPropDamaged(InPlayer : agent) : void =
        Print("Targed is Damaged", ?Duration:=6.0)
        if(FlickShoot:=flickshoot[Obj]):
            FlickShoot.PlayGame(Target)


GameManager := class(creative_device):
    #Pendiente = P(Puede o no ser implementado) #Temporal = T (Utilizadas para pruebas)
    @editable AddTargetCount:button_device=button_device{} #T
    @editable OverlaySlotInfo:[]overlay_slot_info=array{} #P
    @editable SaveDataTemp:input_trigger_device=input_trigger_device{}#T
    @editable PauseResumeTrigger:input_trigger_device = input_trigger_device{}

    @editable Accolades:[]accolades_device=array{}

    @editable PlayerSpawner:player_spawner_device=player_spawner_device{}
    PlayerDataManager:player_data_manager=player_data_manager{}
    var CustomPlayer:[player]custom_player=map{}

    var MapsInitialized:logic=false

    @editable FlickShoots:[]flickshoot=array{}
    var FlickShootMap:[string]flickshoot=map{}

    @editable Trackings:[]tracking=array{}
    var TrackingMap:[string]tracking=map{}

    @editable PropManipulators:[]prop_manipulator_device=array{}
    var PropManSubscriptions : []cancelable = array{}
    @editable Targets:[]creative_prop=array{}
   
    # Runs when the device is started in a running game
    OnBegin<override>()<suspends>:void=
        # Print("###################################################################", ?Duration:=6.0)
        # Print("###################################################################", ?Duration:=6.0)
        GetPlayspace().PlayerRemovedEvent().Subscribe(OnPlayerLeftServer)
        # PlayerSpawner.SpawnedEvent.Subscribe(OnPlayerSpawned)
        # PauseResumeTrigger.PressedEvent.Subscribe(OnScenarioPaused)

        # SaveDataTemp.PressedEvent.Subscribe(SaveTemp)
        # AddTargetCount.InteractedWithEvent.Subscribe(Add)
       
    Add(Agent:agent):void=
        if:
            Player:=player[Agent]
            PlayerObj:=CustomPlayer[Player]
        then:
            PlayerObj.AddTarget()

    #Or data in general this gonna be a quick test
    SaveTemp(Agent:agent):void=
        if(Player:=player[Agent], PlayerObj:=CustomPlayer[Player]) then SaveFavorites(PlayerObj)

    SaveFavorites(PlayerObj:custom_player):void=
        PlayerDataManager.SaveMyFavorites(PlayerObj.Player,PlayerObj.GetFavoriteScenarios())

    InitConvert():void=
        M:routine_manager=routine_manager{}
        M.InitConvert("54")
        M.InitConvert("25")
        M.InitConvert("32")
        M.InitConvert("47")

    AddEmojis(Agent:agent):void=
        M:routine_manager=routine_manager{}
        M.InitTest(Agent)

    ##################
    
    OnPlayerSpawned(Agent:agent):void=
        Print("Jugador acaba de respawnear", ?Duration:=6.0)
        if:
            Player:=player[Agent]
            FortCha:=Agent.GetFortCharacter[]
        then:
            if:
                PlayerExists:=CustomPlayer[Player]
            else:
                PlayerDataManager.InitializePlayer(Player)
                InitializeCustomPlayer(Agent)  

    InitializeCustomPlayer(Agent:agent):void=
        if:
            Player:=player[Agent]
        then:
            FavoritesData:=PlayerDataManager.GetFavoriteScenariosData(Player)
            NewPlayer:=custom_player{Agent:=Agent,Player:=Player,MainUIManager:=InitializeMainUI(FavoritesData)}
            if(set CustomPlayer[Player]=NewPlayer){}
            spawn:
                NewPlayer.InitPlayer()

    InitializeMainUI(FavoritesData:favorite_scenarios):main_ui_manager=
        var ScenariosButtons:[]text_button_base=array{}

        NameFlickShoots:=for(FlickShoot:FlickShoots):
            FlickShoot.Name
        NameTracking:=for(Tracking:Trackings):
            Tracking.Name

        FavoriteTexts:favorites_handler=favorites_handler{}
        FavoriteTexts.Init(FavoritesData)

        MainUIManager:=main_ui_manager{
            MainUI:=main_ui{}
            Favorites:=FavoriteTexts
            FlickShotSize:=NameFlickShoots.Length +50 #Eliminarlo
            TrackingSize:=NameTracking.Length
            Register:=RegisterPlayerToInput
            Unregister:=RegisterPlayerToInput
        }
        MainUIManager.InitScenarios(NameFlickShoots,NameTracking,FavoritesData)
        MainUIManager

    InitializeMaps():void=
        if(MapsInitialized = false):
            for(FlickShoot:FlickShoots):
                if(set FlickShootMap[FlickShoot.Name]=FlickShoot){}
            
            for(Tracking:Trackings):
                if(set TrackingMap[Tracking.Name]=Tracking){}

    RegisterPlayerToInput(Agent:agent):void=
        PauseResumeTrigger.Register(Agent)

    UnRegisterPlayerToInput(Agent:agent):void=
        Print("Estamos quitandole el input al jugador ya que completo el GoalSelection", ?Duration:=6.0)
        PauseResumeTrigger.Unregister(Agent)
        if(PlayerObj:=CustomPlayer[player[Agent]]):
            Print("Se encontro el jugador jiji { PlayerObj.TargetCount}", ?Duration:=6.0)
            set PlayerObj.TargetCount = 0
            Print("Se reseteo el contador { PlayerObj.TargetCount}", ?Duration:=6.0)

    OnScenarioPaused(Agent:agent):void=
        Print("Game Paused", ?Duration:=6.0)
        xp.TaskComplete.Award(Agent)
        if(P:=player[Agent],Player:=CustomPlayer[P]):
            Player.Qt()

    UpdateTargets(TargetManager:target_manager):void=
        block:

    OnPlayerLeftServer(PlayerLeaving:player):void=
        if(PlayerObj:=CustomPlayer[PlayerLeaving]):
    
            var NewCustomPlayerMap:[player]custom_player = map{}

            for(Key->Value : CustomPlayer, Key<> PlayerLeaving):
                set NewCustomPlayerMap = ConcatenateMaps(NewCustomPlayerMap,map{Key=>Value})
            
            set CustomPlayer = NewCustomPlayerMap

    (XP:xp).Award(Agent:agent):void=
        var Index:int=0
        case(XP):
            xp.TaskComplete=>set Index = 0
            xp.RoutineComplete=>set Index = 1
            xp.TenMinutes=>set Index = 2
            xp.TwentyMinutes=>set Index = 3
        if(Accolade:=Accolades[1]) then Accolade.Award(Agent)
    
xp:=enum:
    TaskComplete
    RoutineComplete
    TenMinutes
    TwentyMinutes

info_scenarios:=struct:
    FlickShot:[]text_button_base
    Tracking:[]text_button_base
    PieceControl:[]text_button_base
