using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }
using {player_module.ui_module}
using { /Fortnite.com/UI }
using {/Verse.org/Assets}
using { /Verse.org/Colors/NamedColors }

view:=enum:
    Home #MainNavigation 
    Favorites
    Routine
    RoutineFavorites
     
register_unregister:=type{_(:agent):void}
main_ui_manager:=class(): 
    var FlickShotMap:[string]flickshoot=map{} #Temp hasta saber como manejarlo jijiji porque tambien esta esto inicializado en GameManager

    MainUI:main_ui
    var WidgetTranslator:widget_translator=widget_translator{}
    GamePlayUI:gameplay_ui=gameplay_ui{}

    var Favorites:favorites_handler=favorites_handler{}
    
    FlickShotSize:int
    TrackingSize:int
    var CurrentPage:int=1

    Register:register_unregister
    Unregister:register_unregister 

    var ScenarioSelected:string=""
    #Para saber en que parte de la navegacion esta el jugador 
    var NavigationSection:string=""

    var GoalSelection:tuple(string,int)=("Time",1)
    StringToInt:[string]int=map{"1:00"=>1,"2:00"=>2,"3:00"=>3,"20"=>20,"40"=>40,"60"=>60}

    var IsFavorite:logic=false

    #El index del inicio de las paginas
    IndexMap:[int]int=map{1=>0,2=>10,3=>20,4=>30,5=>40,6=>50,7=>60}
    var HasPage:logic=true #Tenemos que corroborar si esto se cumple cuando inicializamos un nuevo Tab

    var View:view=view.Home

    RoutineManager:routine_manager=routine_manager{}

    InitScenarios(FlickShots:[]string,Tracking:[]string,Fav:favorite_scenarios):void=
        #Para cuando se agregue un nuevo boton a favoritos
        set MainUI.SubscribeButtons = option{BindButtonToInfoPanel}
        GamePlayUI.InitUI()
        TempFlick:=array{"TempFlick1", "TempFlick2", "TempFlick3", "TempFlick4", "TempFlick5", 
            "TempFlick6", "TempFlick7", "TempFlick8", "TempFlick9", "TempFlick10", 
            "TempFlick11", "TempFlick12", "TempFlick13", "TempFlick14", "TempFlick15", 
            "TempFlick16", "TempFlick17", "TempFlick18", "TempFlick19", "TempFlick20", 
            "TempFlick21", "TempFlick22", "TempFlick23", "TempFlick24", "TempFlick25", 
            "TempFlick26", "TempFlick27", "TempFlick28", "TempFlick29", "TempFlick30", 
            "TempFlick31", "TempFlick32", "TempFlick33", "TempFlick34", "TempFlick35", 
            "TempFlick36", "TempFlick37", "TempFlick38", "TempFlick39", "TempFlick40", 
            "TempFlick41", "TempFlick42", "TempFlick43", "TempFlick44", "TempFlick45", 
            "TempFlick46", "TempFlick47", "TempFlick48", "TempFlick49", "TempFlick50"
            }
    

        MainUI.StoreScenarios(
            MakeAndSubscribeScenarios(FlickShots+TempFlick),
            MakeAndSubscribeScenarios(Tracking))

        MainUI.StoreFavoriteScenarios(
            MakeSubscribeFavoritesScenarios(Fav.FlickShot),
            MakeSubscribeFavoritesScenarios(Fav.Tracking))
     
    MakeAndSubscribeScenarios(ScenariosCat:[]string):[]text_button_base=
        for(Scenario:ScenariosCat):
            B:=MakeButton("Quiet",Scenario)
            B.OnClick().Subscribe(ShowInfoPanelScenario)
            B
    
    MakeSubscribeFavoritesScenarios(ScenariosCat:[]string):[]text_button_base=
        for(Scenario:ScenariosCat):
            B:=MakeButton("Quiet",Scenario)
            if(set MainUI.FavoriteButtons.AuxiliarMap[Scenario]=option{B}){}
            B.OnClick().Subscribe(ShowInfoPanelScenario)
            B

    InitRoutine():void=
        var ScenariosButtons:[]text_button_base =array{}
        var RemoveButtons:[]text_button_base =array{}

        ChildsSBRoutine:=for(It:=0..9):#informacion de 10 scenarios
            Number:=text_block{DefaultText:=Text("{It}")}

            Scenario:=MakeButton("Quiet","1234567891012345678912345")
            Scenario.OnClick().Subscribe(HandleScenarioRoutine)
            set ScenariosButtons += array{Scenario}

            Delete:=MakeButton("Quiet","X")
            Delete.OnClick().Subscribe(HandleRemoveScenario)
            set RemoveButtons += array{Delete}

            Slots:=MakeSlots(MakeStackBoxSlot,array{Number,Scenario,Delete},horizontal_alignment.Fill,vertical_alignment.Fill,array{margin{},margin{Left:=20.0,Right:=20.0},margin{}})
            stack_box{Orientation:=orientation.Horizontal,Slots:=Slots}

    HandleScenarioRoutine(Wdata:widget_message):void=
        # Butones de la rutina que mostraran la informacion del scenario para configurarlo
        Print("Message", ?Duration:=6.0)
        RoutineManager

    HandleRemoveScenario(Wdata:widget_message):void=
        Print("Message", ?Duration:=6.0)


    InitializeUI(Agent:agent,Language:string):void=
        set WidgetTranslator.Language = Language

        MakeNavigation()
        NextPageButton:=MakeButton("Quiet","↓")
        NextPageButton.OnClick().Subscribe(HandleNextPage)
        PreviousPageButton:=MakeButton("Quiet","↑")
        PreviousPageButton.OnClick().Subscribe(HandlePreviousPage)

        WidgetsUI := widgets_ui{
            ScenarioPanel:=MakeScenarioPanel(Language)
            PageButtons:=array{NextPageButton,PreviousPageButton}
        }
        
        Agent.AddOverlayInputs(MainUI.InitOverlay(WidgetsUI))
        MainUI.UpdateNavigation(View)#P
        ShowDefaultView() #

    MakeNavigation():void=
        Print("Message", ?Duration:=6.0)
        #Para main
        FavoritesButton:=MakeButton("Quiet",WidgetTranslator.GetNavTranslated("Favorites"))
        FavoritesButton.OnClick().Subscribe(OnFavoritesPressed)
        SettingsButton:=MakeButton("Quiet",WidgetTranslator.GetNavTranslated("Configuration"))
        RoutineButton:=MakeButton("Quiet",WidgetTranslator.GetNavTranslated("RoutineNav"))
        RoutineButton.OnClick().Subscribe(OnRoutinePressed)

        #Categories
        FlickShot:=MakeButton("Quiet","FlickShot")
        FlickShot.OnClick().Subscribe(OnFlickShotPressed)
        Tracking:=MakeButton("Quiet","Tracking")
        Tracking.OnClick().Subscribe(OnTrackingPressed)
        PieceControl:=MakeButton("Quiet","Piece Control")
        PieceControl.OnClick().Subscribe(OnPieceControlPressed)
        FreeBuild:=MakeButton("Quiet","Free Build") #Debe aparecer para rutina y para MainNav
        #...

        #BackToMain in Favorites | BacktoAllScenarios in Routine
        Back:=MakeButton("Quiet",WidgetTranslator.GetNavTranslated("Back"))
        Back.OnClick().Subscribe(OnBackPressed)

        set MainUI.Navigation = navigation{
            Back:=Back
            Settings:=SettingsButton
            Routine:=RoutineButton
            Favorites:=FavoritesButton
            FlickShot:=FlickShot
            Tracking:=Tracking
            PieceControl:=PieceControl
            FreeBuild:=FreeBuild
        }
        #FALTA MANDARLO O GUARDARLO A WIDGET TRANSLATOR PARA TRADUCIR XD

    MakeScenarioPanel(Language:string):scenario_panel=
        #Podemos hacer que modifique los principales GoalSelection en configuracion pero seria de mandar a llamar esos datos al WeakMap si cambio los predeterminados
        TimeGoals:=array{"1:00","2:00","3:00"}
        TargetGoals:=array{"20","40","60"}
        #3 buttons time | 3 buttons targets
        #Creamos 6 butones y se suscriben a HandleScenarioGoalSelection
        ButtonsTime:=for(Txt:TimeGoals):
            B:=MakeButton("Quiet",Txt)
            B.OnClick().Subscribe(HandleScenarioGoalSelection)
            B
        ButtonsTarget:=for(Txt:TargetGoals):
            B:=MakeButton("Quiet",Txt)
            B.OnClick().Subscribe(HandleScenarioGoalSelection)
            B
        PlayButton:=MakeButton("Loud",WidgetTranslator.GetSPTranslated("Play"))
        PlayButton.OnClick().Subscribe(HandlePlay)
        FavoriteButton:=MakeButton("Quiet",WidgetTranslator.GetSPTranslated("Favorite"))
        FavoriteButton.OnClick().Subscribe(HandleStateFavorite)
        FreeTimeButton:=MakeButton("Quiet",WidgetTranslator.GetSPTranslated("Favorite"))
        TimeText:=text_block{DefaultText:=Text(WidgetTranslator.GetSPTranslated("Time")),DefaultTextColor:=White}
        TargetsText:=text_block{DefaultText:=Text(WidgetTranslator.GetSPTranslated("Targets")),DefaultTextColor:=White}

        #Como en widgetTranslator solo con 1 funcion traducimos los widgests a traducir entonces podemos crear aqui mismo los respectivos mapas
        #como se crearon en esa clase y solo mandarlo a llamar

        scenario_panel{
            Favorite:=FavoriteButton
            Play:=PlayButton
            Time:=TimeText
            Targets:=TargetsText
            TimeGoals:=ButtonsTime #No translation
            TargetsGoals:=ButtonsTarget #No translation
        }

    BindButtonToInfoPanel(Button:text_button_base):void=
        Button.OnClick().Subscribe(ShowInfoPanelScenario)
        
    #Dejaremos inicializado el 1minuto como predeterminado y cuando iniciamos el scenariopanel mandamos los botones y la opcion seleccionada para que la pinte
    HandleScenarioGoalSelection(Wdata:widget_message):void=
        ButtonText:=Wdata.Source.CastButton().GetText()
        #No se esta evaluando si en dado caso hay un tiempo de 10:00  MODIFICARLO
        Category:=if(ToString(ButtonText[1])=":")then "Time" else if(ButtonText.Length <=2) then "Target" else "Free" #option 1
        if:
            Goal:=StringToInt[ButtonText]
            set GoalSelection = (Category,Goal)
        then:
            Print("The option or category is {Category} and the objective is {Goal}", ?Duration:=6.0)
            #Actualizamos el UI para que lo recubra un cuadrado al boton o algo indicando que se selecciono eso

    HandlePlay(Wdata:widget_message):void=
        Player:=Wdata.Player
        # if(Root:=Wdata.Source.GetRootWidget[],Ov:=overlay[Root]) then Player.RemoveOverlay(Ov)
        Player.RemoveOverlay(MainUI.Overlay)
        Player.AddOverlay(GamePlayUI.Overlay)
        spawn:
            AwaitGoalReached(Player)
        Register(Player)
        
    AwaitGoalReached(Player:player)<suspends>:void=
        Print("We are waiting to the goal will reached", ?Duration:=6.0)
        #Cuando este el custom cambiar 2 por 1, por si alguien escoje 1 target
        GamePlayUI.Init(GoalSelection)
        GamePlayUI.GoalCompleteEvent.Await()
        Unregister(Player)
        Print("THe goal has been reached", ?Duration:=6.0)
        Player.RemoveOverlay(GamePlayUI.Overlay)
        MainUI.ResetOverlay() #Porque se bugueaba el Scenario Panel ya no se mostraba si le daba play a un scenario en FavNav
        ShowDefaultView()
        Player.AddOverlayInputs(MainUI.Overlay)
   
    HandleNextPage(Wdata:widget_message):void=
        SizeArray:=GetSize()
        # Print("Size Array inside Manager {SizeArray}, Current Page {CurrentPage}", ?Duration:=6.0)
        if:
            HasPage?
            set CurrentPage +=1 
            NewPageStart:=IndexMap[CurrentPage+1] 
            # Print("NewPageStart {NewPageStart}", ?Duration:=6.0)
            Start:=IndexMap[CurrentPage]
            End:=if(SizeArray>NewPageStart):
                NewPageStart-1 
            else: 
                set HasPage =false
                SizeArray 
            # Print("The Start Index is {Start} and The End Index is {End} in HandleNextPage", ?Duration:=6.0)
        then:
            # if(HasPage?) then Print("Estamos mandando un true", ?Duration:=6.0) else Print("Estamos mandando un false", ?Duration:=6.0)
            MainUI.UpdateScenarios(Start, End, View,NavigationSection, CurrentPage,HasPage)
   
    HandlePreviousPage(Wdata:widget_message):void=
        SizeArray:=GetSize()
        if:
            set CurrentPage -=1
            Start:=IndexMap[CurrentPage]
            End:=IndexMap[CurrentPage+1] -1
            # Print("The Start Index is {Start} and The End Index is {End} in HandlePreviousPage", ?Duration:=6.0)
        then:
            set HasPage = true #Porque se asume que regreso de una pagina anterior
            MainUI.UpdateScenarios(Start, End, View,NavigationSection, CurrentPage,HasPage)
            
    GetSize():int=
        if(View = view.Home or View = view.Routine):
            case(NavigationSection):
                "FlickShot"=>FlickShotSize
                "Tracking"=>TrackingSize
                #...
                _=>-1
        else: #View  = Favorites o RoutineFavorites
            case(NavigationSection):
                "FlickShot"=>Favorites.FlickShot.Length
                "Tracking"=>Favorites.Tracking.Length
                #...
                _=>-1
        
    OnSettingsPressed(Wdata:widget_message):void=
        set NavigationSection = "Settings"
        ResetPage()
        
        # Print("Configuration button has been pressed", ?Duration:=6.0)
    
    InitNewPage(Size:int):void=
        EndPage:=if(Size>10):
            set HasPage=true
            9 
        else:
            set HasPage=false
            Size
        
        MainUI.UpdateScenarios(0, EndPage,View, NavigationSection, CurrentPage,HasPage)
 
    OnBackPressed(Wdata:widget_message):void= #De favoritos a Main | "se puede implementar de routine a Main
        set View = view.Home
        ShowDefaultView()
        MainUI.UpdateNavigation(View)
        #Ya que aun no tengo decidido que hacer si estoy En RoutineFavorites si no aparecera el boton favorites o si aparecera pero se da entender que estamos en favorites
        # if(View = view.Favorites or View =view.Routine):
        #     set View = view.Home
        #     ShowDefaultView()
        # else if(View = view.RoutineFavorites):
        #     set View = view.Routine
        # MainUI.UpdateNavigation(View)

       
    ShowDefaultView():void=
        #Resetearlo a la categoria que queramos de momento lo dejamos en FlickShot
        set NavigationSection = "FlickShot"
        ResetPage()
        InitNewPage(GetSize())

    OnFavoritesPressed(Wdata:widget_message):void=
        set View = view.Favorites
        MainUI.UpdateNavigation(View)
        #Return nombre del Navigation y el tamaño de escenarios que tiene
        #Es como si fuera el ShowDefaultView()
        TabSize:=Favorites.GetScenariosToShow() 
        set NavigationSection = TabSize(0)
        ResetPage()
        InitNewPage(TabSize(1))
        #Si necesito usar la pestaña RoutineFavorites seria de modificarlo aqui comprobamos si esta en Routine y si esta seria set view.RoutineFavorite
    
    OnRoutinePressed(Wdata:widget_message):void=
        set View = view.Routine
        set NavigationSection = "Routine"
        ResetPage()
        MainUI.UpdateNavigation(View)
        # Print("Rutina button has been pressed", ?Duration:=6.0)


    OnFlickShotPressed(Wdata:widget_message):void=
        set NavigationSection = "FlickShot"
        ResetPage()
        # Print("FlickShot button has been pressed", ?Duration:=6.0)
        InitNewPage(GetSize())

    OnFreeBuildPressed(Wdata:widget_message):void=
        set NavigationSection = "FreeBuild"
        ResetPage()
        # Print("Free Build button has been pressed", ?Duration:=6.0)

    OnPieceControlPressed(Wdata:widget_message):void=
        set NavigationSection = "PieceControl"
        ResetPage()
        # Print("Piece Control button has been pressed", ?Duration:=6.0)

    OnTrackingPressed(Wdata:widget_message):void=
        set NavigationSection = "Tracking"
        ResetPage()
        # Print("Tracking button has been pressed", ?Duration:=6.0)
        InitNewPage(GetSize())

    ShowInfoPanelScenario(Wdata:widget_message):void= #Aqui mostramos informacion del Scenario Panel
        # Print("Holaaaas button {Wdata.Source.CastButton().GetText()} has been pressed", ?Duration:=6.0)
        ButtonText:=Wdata.Source.CastButton().GetText()
        if(View = view.Routine):
            
        else:
            MainUI.UpdateScenarioTittle(ButtonText)

            set ScenarioSelected = ButtonText
            if(Favorites.CheckFavorite(ScenarioSelected, NavigationSection)?):
                set IsFavorite = true
                MainUI.UpdateFavoriteButton(true)
            else:
                set IsFavorite = false
                MainUI.UpdateFavoriteButton(false)
            ShowScenarioPanel()

    HandleStateFavorite(Wdata:widget_message):void= #Button "Favorite" in ScenarioPanel pressed
        set IsFavorite =if(IsFavorite?) then false else true
        Favorites.UpdateFavorites(ScenarioSelected,NavigationSection)
        MainUI.UpdateFavoritesScenarios(IsFavorite,ScenarioSelected,NavigationSection)

    ResetPage():void=
        Print("Reset Page has been Called we are doing our stuff in {NavigationSection}", ?Duration:=6.0)
        # MainUI.UpdateNavigationMark(NavigationSection)
        set CurrentPage = 1
        HideScenarioPanel()

    HandleFlickShot(Wdata:widget_message):void=
        ButtonText:=Wdata.Source.CastButton().GetText()
        if(FlickScenario:=FlickShotMap[ButtonText]):
            FlickScenario.PlayGame

    ShowScenarioPanel():void=
        #Si el ScenarioPanel esta Hide lo hace visible de lo contrario no hace nada
        Print("ShowScenarioPanel in Manager has been called", ?Duration:=6.0)
        MainUI.ShowScenarioPanel()

    HideScenarioPanel():void=
        Print("HideScenarioPanel in Manager has been called", ?Duration:=6.0)
        MainUI.HideScenarioPanel()
    
favorites_handler:=class():
    var Tracking:[]string = array{}
    var FlickShot:[]string = array{}
    var PieceControl:[]string = array{}

    Init(Favorites:favorite_scenarios):void=
        set Tracking = Favorites.Tracking
        set FlickShot = Favorites.FlickShot
        set PieceControl = Favorites.PieceControl
    
    UpdateFavorites(ScenarioName:string,CurrentTab:string):void=
        NewArray:=MakeNewArray(ScenarioName,CurrentTab)
        # Print("Estamos actualizando el favorito en la clase ahora el size es {NewArray.Length}", ?Duration:=6.0)
        #Estan los dos por si hay una actualizacion ya sea dentro de Favorites o donde estan todos los escenarios#
        if(CurrentTab="Tracking"):
            # Print("Agregandolo en Tracking", ?Duration:=6.0)
            # Print("Antiguo Tamaño :{Tracking.Length}", ?Duration:=6.0)
             set Tracking = NewArray
            # Print("Nuevo Tamaño :{Tracking.Length}", ?Duration:=6.0)
        else if(CurrentTab = "FlickShot") :
            # Print("Agregandolo en FlickShot", ?Duration:=6.0)
            # Print("Antiguo Tamaño :{FlickShot.Length}", ?Duration:=6.0)
            set FlickShot = NewArray
            # Print("Nuevo Tamaño :{FlickShot.Length}", ?Duration:=6.0)
        else if(CurrentTab = "PieceControl"):
            # Print("Agregandolo en Piece Control", ?Duration:=6.0)
            # Print("Antiguo Tamaño :{PieceControl.Length}", ?Duration:=6.0)
            set PieceControl = NewArray
            # Print("Nuevo Tamaño :{PieceControl.Length}", ?Duration:=6.0)

    MakeNewArray(ScenarioName:string,CurrentTab:string):[]string=
        Array:=CurrentTab.GetArray()
        # Print("############### Make New Array ###########", ?Duration:=6.0)
        var NArray:[]string=array{}
        if:
            # Action = "Remove"
            ScenarioToRemove:=Array.Find[ScenarioName]
            NewArray:=Array.RemoveElement[ScenarioToRemove]
            set NArray=NewArray
            # Print("########New Size after Scenario Eliminated {NArray.Length}", ?Duration:=6.0)
        else:
            set NArray = Array+array{ScenarioName}        
        NArray

    CheckFavorite(ScenarioName:string,CurrentTab:string)<transacts>:logic= #Esta en Tracking cambiarlo para general
        Array:=CurrentTab.GetArray()
        if(Array.Find[ScenarioName]):
            # Print("Se encontro en la clase el {ScenarioName}", ?Duration:=6.0)
            true 
        else:
            # Print("No se encontro en la clase el {ScenarioName}", ?Duration:=6.0)
            false

    (CurrentTab:string).GetArray()<transacts>:[]string=
        #Pregunta sobre ambos tab para mostrar si es favorito o no
        if(CurrentTab="Tracking")then Tracking
        else if(CurrentTab = "FlickShot") then FlickShot
        else if(CurrentTab = "PieceControl")then PieceControl
        else array{}
     
    GetScenariosToShow():tuple(string,int)=
        SizeTracking:=Tracking.Length
        SizeFlickShot:=FlickShot.Length
        SizePieceControl:=PieceControl.Length
        #Al presionar el boton Favorites el primero que muestra es FlickShot si todas las demas categorias tienen escenarios
        #de lo contrario mostrara el primero que encuentre con al menos 1 escenario
        if(SizeFlickShot>0) then {"FlickShot",SizeFlickShot} 
        else if(SizeTracking>0) then {"Tracking",SizeTracking}
        else {"PieceControl",SizePieceControl}

navigation:=struct:
    Back:widget = button_quiet{}
    Settings:widget = button_quiet{}
    Routine:widget = button_quiet{}
    Favorites:widget = button_quiet{}
    FlickShot:widget = button_quiet{}
    Tracking:widget = button_quiet{}
    PieceControl:widget = button_quiet{}
    FreeBuild:widget = button_quiet{}
