using { /UnrealEngine.com/Temporary/UI}
using { /Fortnite.com/UI }
using { /Verse.org/Colors }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Colors/NamedColors }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }
using {player_module.ui_module}
using {/Verse.org/Assets}
using { /Verse.org/Random }

buttons_callback:=type{_(:text_button_base):void}
update_scenario_callback:=type{_(:text_button_base):void}

MakeFavoriteButtons<constructor>(Tracking:[]text_button_base,FlickShot:[]text_button_base,PieceControl:[]text_button_base,AuxiliarMap:[string]?text_button_base):=favorite_buttons:
    Tracking:=Tracking
    FlickShot:=FlickShot
    PieceControl:=PieceControl

favorite_buttons:=class():
    var Tracking:[]text_button_base=array{}
    var FlickShot:[]text_button_base=array{}
    var PieceControl:[]text_button_base=array{}
    #Por medio del CurrentTab se sabra a que categoria pertenece y lo guardara
    #El nombre es Key porque al seleccionar un Scenario no importa si esta en Home o Favorites y al presionar el boton Favorito mandamos el nombre
    var AuxiliarMap:[string]?text_button_base=map{}


player_UI:=class(player_library):
    PlayerDataManager:player_data_manager=player_data_manager{}
    # Text<localizes>(InText : string) : message = "{InText}"
    var I:int =0

    var AllTexts:[]string=array{}
    var ButtonTexts:[stack_box][]string=map{}

    var Overlay:overlay=overlay{}
    var OverlaySlots:[]overlay_slot=array{}
    #LanguageUI y el apartado de settings para cambiar el idioma
    ConfirmButton:button_loud=button_loud{}
    LanguageTitle:text_block=text_block{}
    var ButtonSelected:widget=button_quiet{}
    var ButtonLanguage:widget=button_quiet{}

    LanguageManager(Wdata:widget_message):void=
        State:=ConfirmButton.GetVisibility()
        if(State.IsHide[]) then ShowWidget(ConfirmButton)
        Language:=Wdata.Source.CastButton().GetText()
        ButtonSelected.SetEnabled(true)
        Wdata.Source.SetEnabled(false)
        set ButtonSelected = Wdata.Source
        TextMap:=CheckMyOption(Wdata.Source,ButtonLanguage,Language)
        if:
            Title:=ChooseLanguageMap[Language]
        then:
            LanguageTitle.SetText(Text(Title))

    CheckMyOption(OptionSelected:widget,MyOption:widget,Language:string):void=
        if(OptionSelected = MyOption,Translated:=SelectedMap[Language]):
            ConfirmButton.SetEnabled(false)
            ConfirmButton.SetText(Text(Translated))
        else if(Translated:=SaveMap[Language]):
            ConfirmButton.SetEnabled(true)
            ConfirmButton.SetText(Text(Translated))

    MakeSBLanguage(Langs:[]int,Margins:[]margin):[]stack_box_slot=
        for:
            It:=0..2
            Index:=Langs[It]
            Language:=Languages[Index]
            Margin:=Margins[It]
        do:
            Button:=MakeButton("Quiet",Language)
            Button.OnClick().Subscribe(LanguageManager)
            MakeStackBoxSlot(Button,horizontal_alignment.Fill, vertical_alignment.Fill, Margin)

gameplay_ui:=class():
    #V1
    Overlay:overlay=overlay{}
    var OverlaySlots:[]overlay_slot=array{}
    var GoalCompleteEvent<public> : event() = event(){}
    var PauseEvent<public> : event() = event(){}
    var Minutes:int=0
    var Seconds:int=0
    var TargetGoal:int=0
    RemainingTimeTextBlock<private> : text_block = text_block{} 
    RemainingTimeText<localizes><private>(String : string) : message = "{String}"
    RemainingTargetText<localizes><private>(String:string):message="Target Remaining {String}  "
    # The timer "precision": how often, in seconds, it ticks.
    TimerTickPeriod<private> : float = 1.0
    var IsPaused:logic=false

    Init(GoalSelection:tuple(string,int)):void=
        Print("The goal is init", ?Duration:=6.0)
        if(GoalSelection(0)="Time"):
            Print("We got time in our goal selection ", ?Duration:=6.0)
            set Minutes = GoalSelection(1)
            StartCountdown()
        else if(GoalSelection(0)="Target"):
            Print("We got time in our Target selection ", ?Duration:=6.0)
            set TargetGoal = GoalSelection(1)
            RemainingTimeTextBlock.SetText(RemainingTargetText("0 / {TargetGoal}"))
        else:
        
    InitUI():void=
        Time:=overlay_slot:
            HorizontalAlignment:=horizontal_alignment.Center
            VerticalAlignment:=vertical_alignment.Center
            Widget:=RemainingTimeTextBlock
        Overlay.AddWidget(Time)
       
    StartCountdown<public>() : void=
        UpdateUITimer()
        spawn{SignalRecived()}
        spawn{RunCountdown()}

    SignalRecived()<suspends>:void=
        loop:
            PauseEvent.Await()
            Print("Señal recivida dentro del Signal Recived", ?Duration:=6.0)
            if(IsPaused?) {set IsPaused = false,Print("Resume Timer", ?Duration:=6.0) }
            else {set IsPaused = true,Print("Pause Timer", ?Duration:=6.0)}

    L()<suspends>:void=
        
            Winner:=race:
                block:
                    Time:=spawn{RunCountdown()}
                    Time.Await()
                    "Time"
                block:
                    GoalCompleteEvent.Await()
                    Print("Se completo ", ?Duration:=6.0)
                    "Complete"
                block:
                    PauseEvent.Await()
                    Print("Pausando el cronometro", ?Duration:=6.0)
                    "Pause/Resume"
            set IsPaused =true
            # if(Winner="Complete" or Winner="Stopped"): #Se completo o se cancelo
            #     Print("######Reset Logic Paused", ?Duration:=6.0)
            #     set IsPaused = false
            #     break
            # else: 
                # if(Winner="Pause/Resume")then if(IsPaused?){set IsPaused = false,Print("Resume Timer", ?Duration:=6.0) } else {set IsPaused = true,Print("Pause Timer", ?Duration:=6.0)}
                
         
    StateTimer()<suspends>:void= #Falla cuando manda 2 señales #Tambien seria de verificar cuando el usuario cambia de scenario??
        loop:
            Winner:=race:
                block:
                    PauseEvent.Await()
                    Print("We got th signal in our StateFunction", ?Duration:=6.0)
                    false
                block:
                    GoalCompleteEvent.Await()
                    true
            if(Winner?):
                Print("######Reset Logic Paused", ?Duration:=6.0)
                set IsPaused = false
                break
            else: 
                if(IsPaused?) {set IsPaused = false,Print("Resume Timer", ?Duration:=6.0) , RunCountdown()}
                else {set IsPaused = true,Print("Pause Timer", ?Duration:=6.0)}
        
    RunCountdown<private>()<suspends> : void = #Copiar el timer del otro proyecto jijij
        loop:
            if(IsPaused =false):
                Sleep(TimerTickPeriod)

                if(Seconds=0):
                    if(Minutes >0):
                        set Minutes -= 1
                        set Seconds = 59
                else:
                    set Seconds -= 1
                UpdateUITimer()

                if (Minutes = 0 and Seconds = 0):
                    GoalCompleteEvent.Signal()
                    break
            else:
                PauseEvent.Await()
                if(IsPaused?) {Print("logic is true", ?Duration:=6.0) }
                else {Print("Logic is false", ?Duration:=6.0)}
           

    CheckPause()<transacts><decides>:void=
        IsPaused=true
     
    UpdateUITimer<private>() : void =
        var AddZero:string=":"
        if(Seconds<=9)then set AddZero = ":0" else ":"
        RemainingTimeTextBlock.SetText(RemainingTimeText("{Minutes}{AddZero}{Seconds}"))

    UpdateUITarget(TargetCount:int):void=
        RemainingTimeTextBlock.SetText(RemainingTargetText("{TargetCount} / {TargetGoal}"))
        if(TargetGoal=TargetCount) then GoalCompleteEvent.Signal()

language_ui:=class(player_UI):
    LanguageSavedEvent<public> : event(string) = event(string){}
   
    ConfirmLanguage(Wdata:widget_message):void=
        KeyB:=Wdata.Source.CastButton().GetText().GetKey(SaveMap)
        Player:=Wdata.Player
        Player.RemoveOverlay(Overlay)
        PlayerDataManager.SaveLanguage(Player,KeyB)
        LanguageSavedEvent.Signal(KeyB)
             
    MakeOverlay():overlay=
        CodeTextBlock:text_block=text_block{DefaultTextColor:=White,DefaultShadowColor:=Black,DefaultShadowOpacity:=1.0,DefaultShadowOffset:=option{vector2{X:=1.0,Y:=1.0}},DefaultText:=Text("1013-0100-0966")}
        ConfirmButton.OnClick().Subscribe(ConfirmLanguage)
        LanguageTitle.SetText(Text("Choose your language"))

        Backgroundtitle:=color_block{DefaultColor:=MakeColorFromHex("#0b214c"),DefaultDesiredSize:=vector2{X:=1200.0,Y:=100.0}}
        Backgroundbody:=color_block{DefaultColor:=MakeColorFromHex("#123a8a"),DefaultDesiredSize:=vector2{X:=1200.0,Y:=492.0}}
  
        LeftLanguages:=array{0,3,7}
        CenterLanguages:=array{1,4,5}
        RightLanguages:=array{2,6,8}
        Margins:=array{margin{},margin{Top:=25.0,Bottom:=25.0},margin{}}

        LeftSlots:=MakeSBLanguage(LeftLanguages,Margins)

        CenterSlots:=MakeSBLanguage(CenterLanguages,Margins)

        RightSlots:=MakeSBLanguage(RightLanguages,Margins)

        set OverlaySlots += array:
            MakeOverlaySlot(Backgroundtitle,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=241.0})
            MakeOverlaySlot(Backgroundbody,horizontal_alignment.Center,vertical_alignment.Center,margin{Top:=55.0})
            MakeOverlaySlot(LanguageTitle,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=250.0})
            MakeOverlaySlot(stack_box{Orientation:=orientation.Vertical,Slots:=LeftSlots},horizontal_alignment.Center,vertical_alignment.Center,margin{Right:=320.0})
            MakeOverlaySlot(stack_box{Orientation:=orientation.Vertical,Slots:=CenterSlots},horizontal_alignment.Center,vertical_alignment.Center,margin{})
            MakeOverlaySlot(stack_box{Orientation:=orientation.Vertical,Slots:=RightSlots},horizontal_alignment.Center,vertical_alignment.Center,margin{Left:=320.0})
            MakeOverlaySlot(ConfirmButton,horizontal_alignment.Center,vertical_alignment.Center,margin{Top:=250.0})
            MakeOverlaySlot(CodeTextBlock,horizontal_alignment.Center,vertical_alignment.Top,margin{Top:=10.0})
            
        set Overlay = overlay{Slots:=OverlaySlots}
        HideWidget(ConfirmButton)
        Overlay

main_ui:=class(player_UI):
    #Widget
    var SBNavigator:stack_box=stack_box{Orientation:=orientation.Vertical} #Este array contiene solo los botones que permanecerán fijos en la interfaz
    var FavoritesNavigator:stack_box=stack_box{Orientation:=orientation.Vertical}

    var Navigator:stack_box=stack_box{Orientation:=orientation.Vertical}
    var Navigation:navigation=navigation{} #Settings,Routine,Favorites

    #Los botones de los Scenarios son importante porque en el Manager solo mandaremos el index y de acuerdo a eso jala los botones y los muestra
    var FlickShootButtons:[]text_button_base=array{}
    var TrackingButtons:[]text_button_base=array{}
    var FavoriteButtons:favorite_buttons=favorite_buttons{}

    var SBScenarios:stack_box=stack_box{Orientation := orientation.Vertical}
    var SBScenarioPanel:stack_box=stack_box{Orientation:=orientation.Vertical}

    var SBRoutine:stack_box=stack_box{Orientation:=orientation.Vertical}
    AuxiliarTextRoutine:text_block=text_block{}
    var ChildsSBRoutine:[]stack_box=array{}
    ConfirmRoutine:text_button_base=button_loud{}
    TitleRoutine:text_block=text_block{DefaultTextColor:=White}

    var SubscribeButtons:?buttons_callback=false

    var MarkNavigator:[]color_block=array{}
    var MarkFavoriteFilter:[]color_block=array{}

    var NextPageButton:text_button_base=button_loud{}
    var PreviousPageButton:text_button_base=button_loud{}
    PageNumber:text_block=text_block{}
    Heart:color_block=color_block{}
    var ScenarioTitle:text_block=text_block{}
 
    InitOverlay(WidgetInfo:widgets_ui):overlay=
        # MakeOverlaySlot(button_quiet{}, horizontal_alignment.Center, vertical_alignment.Center, margin{})
        #BackGround
        # InitBackground()
        InitHandlePageButtons(WidgetInfo.PageButtons)
        # InitFavoritesNavigation(WidgetInfo.FavoriteNav)
        # InitNavigator(WidgetInfo.Navigation)
        InitScenarioPanel(WidgetInfo.ScenarioPanel)
        InitRoutineContainer() 
        set Overlay = overlay{Slots:=OverlaySlots}

    InitRoutineContainer():void=
        #Se tiene pensado en crear los N botones para los scenarios que se mostraran se iran haciendo visibles de acuerdo al numero de scenarios que se vayan a agregar 
        #a esa rutina en particular de la misma manera que desaparecer si en dado caso llega a 11 solo se mostraria 1 de los 10, regresa de pagina se muestran todos los botones
        #con los nombres de los scenarios de esa parte. Estariamos guardando los 10 stackbox, accedemos a los slots en donde 0 es el numero y 1 el nombre para modificarlos

        # set ChildsSBRoutine=for(It:=0..9):#informacion de 10 scenarios
        #     Number:=text_block{DefaultText:=Text("{It}")}
        #     Scenario:=MakeButton("Quiet","1234567891012345678912345")
        #     Delete:=MakeButton("Quiet","X")
        #     Slots:=MakeSlots(MakeStackBoxSlot,array{Number,Scenario,Delete},horizontal_alignment.Fill,vertical_alignment.Fill,array{margin{},margin{Left:=20.0,Right:=20.0},margin{}})
        #     stack_box{Orientation:=orientation.Horizontal,Slots:=Slots}
        

        TitleSlot:=MakeStackBoxSlot(TitleRoutine,horizontal_alignment.Center,vertical_alignment.Center,margin{})
        ConfirmSlot:=MakeStackBoxSlot(ConfirmRoutine,horizontal_alignment.Fill,vertical_alignment.Fill,margin{Top:=40.0})
        SBSlots:=MakeSlotsSameMargin(
            MakeStackBoxSlot,
            ChildsSBRoutine,
            horizontal_alignment.Fill,
            vertical_alignment.Fill,
            margin{Top:=30.0}
        )
        AuxiliarTextRoutine.SetText(Text("MMMMMMMMMMMMMMMMMMMMMMMMMWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"))
        set SBRoutine = stack_box{
            Orientation:=orientation.Vertical
            Slots:=array{TitleSlot} + SBSlots + array{ConfirmSlot}
        }

        SlotAuxiliarText:=MakeStackBoxSlot(AuxiliarTextRoutine,horizontal_alignment.Center,vertical_alignment.Center,margin{Top:=700.0})
        SlotSBRoutine:=MakeStackBoxSlot(SBRoutine,horizontal_alignment.Fill,vertical_alignment.Fill,margin{})
        
        set OverlaySlots+=array{(
            MakeOverlaySlot(
                stack_box{
                    Orientation:=orientation.Horizontal,
                    Slots:=array{SlotAuxiliarText,SlotSBRoutine}},
                horizontal_alignment.Center,
                vertical_alignment.Center,
                margin{Top:=30.0,Right:=1400.0}
            )
        )}
        Print("Se termino", ?Duration:=6.0)
        
    HideScenarioRoutine(Index:int):void=
        
        if(ScenarioToHide:=ChildsSBRoutine[Index]):
            HideWidget(ScenarioToHide)
        #-1 Significa que mostrara 1 scenario ya que se completaron 10
        else if(Index = -1):
            for(It:=1..9,ScenarioToHide:=ChildsSBRoutine[It]) do HideWidget(ScenarioToHide)
            
        #-2 significa que escondera todos
        else:
            for(SB:ChildsSBRoutine) do HideWidget(SB)


    InitBackground():void=
        set OverlaySlots +=array{MakeOverlaySlot(color_block{DefaultColor:=MakeColorFromHex("2B2D42"),DefaultDesiredSize:=vector2{X:=1920.0,Y:=1080.0}},horizontal_alignment.Center,vertical_alignment.Center,margin{})} 
        set OverlaySlots +=array{MakeOverlaySlot(color_block{DefaultColor:=MakeColorFromHex("2B2D42"),DefaultDesiredSize:=vector2{X:=900.0,Y:=900.0}},horizontal_alignment.Center,vertical_alignment.Center,margin{})} 

    InitHandlePageButtons(PageButtons:[]text_button_base):void=
        if(NextP:=PageButtons[0],PreviousP:=PageButtons[1]):
            set NextPageButton =NextP
            set PreviousPageButton = PreviousP
        PreviousPageButtonSlot:=MakeOverlaySlot(PreviousPageButton,horizontal_alignment.Right,vertical_alignment.Top,margin{Top:=60.0,Right:=400.0})
        NextPageButtonSlot:=MakeOverlaySlot(NextPageButton,horizontal_alignment.Right,vertical_alignment.Bottom,margin{Bottom:=60.0,Right:=400.0})
        PageText:=MakeOverlaySlot(PageNumber,horizontal_alignment.Center,vertical_alignment.Bottom,margin{Bottom:=30.0})
        set OverlaySlots += array{NextPageButtonSlot,PreviousPageButtonSlot,PageText}
        HideWidget(PreviousPageButton)
       
    var MainSBSlot:?overlay_slot=false
    InitScenarioPanel(ScnPanel:scenario_panel):void=
        #Diseño Temporal
        var MainSlots:[]stack_box_slot=array{}

        ScenarioTitleSlot:=MakeStackBoxSlot(ScenarioTitle,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=30.0})

        HeartImage:=MakeStackBoxSlot(Heart,horizontal_alignment.Center,vertical_alignment.Center,margin{})
        ButtonFavoriteSlot:=MakeStackBoxSlot(ScnPanel.Favorite,horizontal_alignment.Center,vertical_alignment.Center,margin{Right:=10.0})
        SlotsAction:=array{ButtonFavoriteSlot,HeartImage}
        StackBoxFavorite:=MakeStackBoxSlot(stack_box{Orientation:=orientation.Horizontal,Slots:=SlotsAction},horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=30.0})

        TimeTittle:=MakeStackBoxSlot(ScnPanel.Time,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=20.0})
    
        MarginTime:[]margin=array{margin{},margin{Right:=40.0,Left:=40.0},margin{}}
        SlotsTime:=MakeSlots(MakeStackBoxSlot,ScnPanel.TimeGoals,horizontal_alignment.Center,vertical_alignment.Center,MarginTime)
        StackBoxTime:=MakeStackBoxSlot(stack_box{Orientation:=orientation.Horizontal,Slots:=SlotsTime},horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=15.0})
    
        FreeTimeButton:=MakeButton("Quiet","Free") #Pendiente
        FreeTime:=MakeStackBoxSlot(FreeTimeButton,horizontal_alignment.Center,vertical_alignment.Center,margin{Top:=20.0,Bottom:=40.0})

        TargetTittle:=MakeStackBoxSlot(ScnPanel.Targets,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=30.0})

        MarginTargets:[]margin=array{margin{},margin{Right:=30.0,Left:=30.0},margin{}}
        SlotsTarget:=MakeSlots(MakeStackBoxSlot,ScnPanel.TargetsGoals,horizontal_alignment.Center,vertical_alignment.Center,MarginTargets)
        StackBoxTarget:=MakeStackBoxSlot(stack_box{Orientation:=orientation.Horizontal,Slots:=SlotsTarget},horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=40.0})
    
        # CustomButton:=MakeButton("Quiet","Custom") #Pendiente ? o talvez eliminarlo
        # Custom:=MakeStackBoxSlot(CustomButton,horizontal_alignment.Center,vertical_alignment.Center,margin{Right:=0.0,Top:=0.0,Left:=0.0,Bottom:=0.0})

        PlayButtonSlot:=MakeStackBoxSlot(ScnPanel.Play,horizontal_alignment.Fill,vertical_alignment.Fill,margin{Top:=80.0})

        set MainSlots += array{ScenarioTitleSlot,TimeTittle,StackBoxTime,FreeTime,TargetTittle,StackBoxTarget,StackBoxFavorite,PlayButtonSlot}
        set SBScenarioPanel = stack_box{Orientation:=orientation.Vertical,Slots:=MainSlots}
        SB:=MakeOverlaySlot(SBScenarioPanel,horizontal_alignment.Right,vertical_alignment.Center,margin{Right:=20.0})
        set MainSBSlot =option{SB}
        set OverlaySlots += array{SB}

    InitNavigator(Buttons:[]widget):void=
        Temp:=button_quiet{DefaultText:=Text("Leave")}
        Temp.OnClick().Subscribe(RemoveOverlaya)

        var Slots:[]stack_box_slot=array{}
        for(Button:Buttons):
            set Slots += array{MakeStackBoxSlot(Button, horizontal_alignment.Fill,vertical_alignment.Fill,margin{Bottom:=25.0})}
            CB:=color_block{DefaultDesiredSize:=vector2{X:=200.0,Y:=5.0},DefaultColor:=White}
            set MarkNavigator +=array{CB}
            set Slots +=array{MakeStackBoxSlot(CB, horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=20.0})}

        Print("Size Mark Navigator {MarkNavigator.Length}", ?Duration:=6.0)
            
        StackBoxNavigator:stack_box=stack_box{Orientation:=orientation.Vertical,Slots:=Slots}
        SlotStackBoxMainNavigator:=MakeOverlaySlot(StackBoxNavigator,horizontal_alignment.Left,vertical_alignment.Center,margin{})
        StackBoxNavigator.AddWidget(MakeStackBoxSlot(Temp,horizontal_alignment.Fill,vertical_alignment.Fill,margin{Bottom:=35.0})) #Temp
        set SBNavigator = StackBoxNavigator
      
        set OverlaySlots += array{SlotStackBoxMainNavigator}

    InitFavoritesNavigation(Buttons:[]widget):void=
        Slots:=MakeSlotsSameMargin(MakeStackBoxSlot,Buttons,horizontal_alignment.Fill,vertical_alignment.Fill,margin{Bottom:=25.0})
        StackBoxFilter:stack_box=stack_box{Orientation:=orientation.Vertical,Slots:=Slots}
        SlotStackFilter:=MakeOverlaySlot(StackBoxFilter,horizontal_alignment.Left,vertical_alignment.Center,margin{Left:=0.0}) #Se elimino porque se agrega al cambiar a FavNav
        # HideWidget(StackBoxFilter)

        set FavoritesNavigator = StackBoxFilter

        # set OverlaySlots += array{SlotStackFilter}

    UpdateNavigationMark(CurrentTab:string):void= 
        #Settings Favoritos Rutina FlickShot Piece Control Tracking FreeBuild
        Print("###############La Navigation que estamos reciviendo es {CurrentTab}", ?Duration:=6.0)
        var Index:int=0
        if(CurrentTab ="Settings") {set Index =6,Print("El tab es Configuracion {Index}", ?Duration:=6.0)}
        else if(CurrentTab ="Routine") {set Index = 1,Print("El tab es Rutina {Index}", ?Duration:=6.0)}
        else if(CurrentTab ="FlickShot") {set Index =2,Print("El tab es FlickShot {Index}", ?Duration:=6.0)}
        else if(CurrentTab ="PieceControl") {set Index =4,Print("El tab es PieceControl {Index}", ?Duration:=6.0)}
        else if(CurrentTab ="Tracking") {set Index =3,Print("El tab es Tracking {Index}", ?Duration:=6.0)}
        else if(CurrentTab ="FreeBuild") {set Index =5,Print("El tab es FreeBuild {Index}", ?Duration:=6.0)}
        else {set Index =0,Print("El tab deberia de ser Favoritos {Index}", ?Duration:=6.0)}
       
        ColorsA:[]color=array{Blue,Yellow,Green,Black,White,Red,Purple}
        Print("El index tiene un valor de{Index}", ?Duration:=6.0)
        for(It->Mark:MarkNavigator):
            if(It=Index):
                Mark.SetColor(Blue)
            else:
                Mark.SetColor(White)

    RemoveOverlaya(Wdata:widget_message):void= #Temp
        Player:=Wdata.Player
        if(Root:=Wdata.Source.GetRootWidget[],Ov:=overlay[Root]) then Player.RemoveOverlay(Ov)

    ResetOverlay():void=
        set Overlay = overlay:
            Slots:=array:
                MakeOverlaySlot(color_block{DefaultColor:=MakeColorFromHex("2B2D42"),DefaultDesiredSize:=vector2{X:=1920.0,Y:=1080.0}},horizontal_alignment.Center,vertical_alignment.Center,margin{})
                MakeOverlaySlot(SBNavigator,horizontal_alignment.Left,vertical_alignment.Center,margin{})
                MakeOverlaySlot(SBScenarioPanel,horizontal_alignment.Right,vertical_alignment.Center,margin{Right:=20.0})
                MakeOverlaySlot(PreviousPageButton,horizontal_alignment.Right,vertical_alignment.Top,margin{Top:=60.0,Right:=400.0})
                MakeOverlaySlot(NextPageButton,horizontal_alignment.Right,vertical_alignment.Bottom,margin{Bottom:=60.0,Right:=400.0})


    ###########################################
    #Creacion de Rutina
    #Llama a la funcion
    #Variable Int para llevar la cantidad de Scenarios agregados
    #Creara un Boton con el nombre del scenario
    #Creara un boton con el nombre de Eliminar
    #Cuando alcance el maximo de scenarios mostrados automaticamente pasara a la siguiente pagina y muestra el siguiente elemento
    #Repetimos procedimineto
    #Si el jugador presiona para regresar la anterior pagina mostrara los agregados y si agrega otro automaticamente pasar a la siguiente pagina con el 
    #nuevo conjunto 

    StoreScenarios(FlickShots:[]text_button_base,Tracking:[]text_button_base):void=
        Print("Tamaño recibido en FlickShots {FlickShots.Length}", ?Duration:=6.0)
        set FlickShootButtons = FlickShots
        set TrackingButtons = Tracking
             
    StoreFavoriteScenarios(FlickShot:[]text_button_base,Tracking:[]text_button_base):void=
        set FavoriteButtons.FlickShot = FlickShot
        set FavoriteButtons.Tracking = Tracking

    UpdateFavoriteButton(State:logic):void=
        if(State?):
            Print("Se agrego a favorito cambiando a color rojo", ?Duration:=6.0)
            Heart.SetColor(Red) 
        else:
            Print("Ya no esta en favorito cambiando a color blanco", ?Duration:=6.0)
            Heart.SetColor(White)

    ShowScenarioPanel():void=
        State:=SBScenarioPanel.GetVisibility()
        if(State.IsHide[]):
            Print("Estaba escondido pero ahorita lo mostraremos en la funcion ShowScenarioPanel", ?Duration:=6.0)
            ShowWidget(SBScenarioPanel)
        else:
            Print("Esta visible asi que no es necesario que lo mostremos en la funcion ShowScenarioPanel", ?Duration:=6.0)

    HideScenarioPanel():void=
        State:=SBScenarioPanel.GetVisibility()
        DebugVisibility(State)
        if(State.IsVisible[]):
            Print("Estaba Visible pero ahorita lo escondemos en la funcion HideScenarioPanel", ?Duration:=6.0)
            HideWidget(SBScenarioPanel)
        else:
            Print("No esta visible asi que no es necesario esconderlo en la funcion HideScenarioPanel", ?Duration:=6.0)


    UpdateNavigation(Nav:view):void=
        #Funciona quitar y colocar el widget del nav sin bug de momento
        if(Nav = view.Favorites):
            Print("Se recibio View Favoritos", ?Duration:=6.0)
            AuxiliarTextRoutine.SetText(Text(""))
            AddNewNavigation(
                array{
                    Navigation.Back
                    Navigation.FlickShot
                    Navigation.Tracking
                    Navigation.PieceControl
                }
            ) 
           
        else if(Nav = view.Routine): 
            Print("Se recibio View Routine", ?Duration:=6.0)
            AuxiliarTextRoutine.SetText(Text("MMMMMMMMMMMMMMMMMMMMMMMMMWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW"))
            AddNewNavigation(
                array{
                    Navigation.Back
                    Navigation.Favorites
                    Navigation.FreeBuild
                    Navigation.FlickShot
                    Navigation.Tracking
                    Navigation.PieceControl
                }
            )

        else if(Nav = view.Home):
            AddNewNavigation(
                Print("Se recibio View Home", ?Duration:=6.0)
                #Home Navigation
                AuxiliarTextRoutine.SetText(Text(""))
                array{
                    Navigation.Settings
                    Navigation.Favorites
                    Navigation.Routine
                    Navigation.FlickShot
                    Navigation.Tracking
                    Navigation.PieceControl
                    Navigation.FreeBuild
                }
            ) 

    AddNewNavigation(Widgets:[]widget):void=
        Overlay.RemoveWidget(SBNavigator)
        SB:=MakeNavigationContainer(MakeSlotsSameMargin(MakeStackBoxSlot,Widgets,
            horizontal_alignment.Fill,vertical_alignment.Fill,margin{Bottom:=20.0})
        )
        set SBNavigator = SB
        Overlay.AddWidget(MakeOverlaySlot(SB,horizontal_alignment.Left,vertical_alignment.Center,margin{}))

    UpdateIndexPage(Page:int):void=
        State:=PageNumber.GetVisibility()
        if(State.IsHide[]) then ShowWidget(PageNumber)
        PageNumber.SetText(Text("{Page}"))

    UpdateScenarioTittle(ScenarioName:string):void=
        #Dependiendo el tamaño del nombre tenemos que hacer unas cuantas modificaciones Cuales no se porque no tenemos FontSize :(
        ScenarioTitle.SetText(Text("{ScenarioName}"))

    UpdateFavoritesScenarios(State:logic,ScenarioName:string,CurrentTab:string):void=
        UpdateFavoriteButton(State)
        var ButtonTemp:text_button_base=button_quiet{}
        if: #Obtenemos el boton que sera eliminado 
            Auxiliar:=FavoriteButtons.AuxiliarMap[ScenarioName]?
            set FavoriteButtons.AuxiliarMap[ScenarioName]=false
            set ButtonTemp = Auxiliar
        else:
            set ButtonTemp = MakeButton("Quiet",ScenarioName)
            if(Function:=SubscribeButtons?,set FavoriteButtons.AuxiliarMap[ScenarioName] = option{ButtonTemp}) then Function(ButtonTemp)
       
        NewArray:=MakeNewArray(ButtonTemp,CurrentTab)
        if(CurrentTab="Tracking"):
            Print("Agregandolo en Tracking", ?Duration:=6.0)
            Print("Antiguo Tamaño :{FavoriteButtons.Tracking.Length}", ?Duration:=6.0)
            set FavoriteButtons.Tracking = NewArray
            Print("Nuevo Tamaño :{FavoriteButtons.Tracking.Length}", ?Duration:=6.0)
        else if(CurrentTab = "FlickShot") :
            Print("Agregandolo en FlickShot", ?Duration:=6.0)
            Print("Antiguo Tamaño :{FavoriteButtons.Tracking.Length}", ?Duration:=6.0)
            set FavoriteButtons.FlickShot =NewArray
            Print("Nuevo Tamaño :{FavoriteButtons.FlickShot.Length}", ?Duration:=6.0)
        else if(CurrentTab = "PieceControl"):
            Print("Agregandolo a PieceControl", ?Duration:=6.0)
            set FavoriteButtons.PieceControl =NewArray

    MakeNewArray(Scenario:text_button_base,CurrentTab:string):[]text_button_base=
        Array:=GetScenarios(view.Favorites,CurrentTab)
        Print("Size Button Array is {Array.Length}", ?Duration:=6.0)
        if:
            # Action = "Remove" #Aqui no es tan necesario ya que si no lo encuentra significa que se esta agregando un nuevo boton
            ScenarioToRemove:=Array.Find[Scenario]
            NewArray:=Array.RemoveElement[ScenarioToRemove]
        then:
            NewArray
        else:
            Array + array{Scenario}
      
    UpdateScenarios(Start:int,End:int,View:view,CurrentNav:string,Page:int,HasPageAvailable:logic):void=
      
        if(Page=1) then PreviousPageButton.SetVisibility(widget_visibility.Collapsed) else PreviousPageButton.SetVisibility(widget_visibility.Visible)
        if(HasPageAvailable?) then NextPageButton.SetVisibility(widget_visibility.Visible) else NextPageButton.SetVisibility(widget_visibility.Collapsed)
        Print("The Current Tab is {CurrentNav}", ?Duration:=6.0)
        if(Scenarios:=GetScenarios(View,CurrentNav),Scenarios.Length>0):
            WidgetsToShow:=for(Iteration:=Start..End,B:=Scenarios[Iteration])do B
            UpdateIndexPage(Page)
            # Print("Next Page We are gonna show or we got {WidgetsToShow.Length}", ?Duration:=6.0)
            # Print("We got {SBScenarios.Slots.Length} elements in our SBScenarios OLD data", ?Duration:=6.0)
            Overlay.RemoveWidget(SBScenarios)
            set SBScenarios = MakeScenarioContainer(WidgetsToShow)
            # Print("New We got {SBScenarios.Slots.Length} elements in our SBScenarios", ?Duration:=6.0)
            SlotSBScenarios:=MakeOverlaySlot(SBScenarios,horizontal_alignment.Left,vertical_alignment.Top,margin{Left:=600.0,Top:=100.0})
            Overlay.AddWidget(SlotSBScenarios)
        else:
            HandleEmptyScenario()

    GetScenarios(View:view,CurrentNav:string)<transacts>:[]text_button_base=
        if(View = view.Home or View = view.Routine):
            case(CurrentNav):
                "FlickShot"=>FlickShootButtons
                "Tracking"=>TrackingButtons
                #...
                _=>array{}
        else: #View  = Favorites o RoutineFavorites
            case(CurrentNav):
                "FlickShot"=>FavoriteButtons.FlickShot
                "Tracking"=>FavoriteButtons.Tracking
                #...
                _=>array{}
                
    HandleEmptyScenario():void=
        Print("Esta vacio pa xd para mientras este mensaje JJAJAJ", ?Duration:=6.0)
        Overlay.RemoveWidget(SBScenarios) 
        HideWidget(PageNumber)

    MakeScenarioContainer(Widgets:[]widget):stack_box=
        stack_box:
            Orientation:=orientation.Vertical
            Slots:=MakeSlotsSameMargin(MakeStackBoxSlot,Widgets,horizontal_alignment.Fill,vertical_alignment.Fill,margin{Bottom:=35.0})

    MakeNavigationContainer(Slots:[]stack_box_slot):stack_box=
        stack_box:
            Orientation:=orientation.Vertical
            Slots:=Slots

    MakeNewRoutineSB():void=
        MainSB:=stack_box:
            Orientation:=orientation.Vertical


    ########################################################################
    
    # PlayScenario(Wdata:widget_message):void=
    #     if(Obj:=ButtonsFlickshot[BSelected]):
    #         Print("El escenario que escogiste se llama {Obj.Name}", ?Duration:=6.0)
    #         # MakeDebugBox(Obj.MaximumPosition,Obj.MinimumPosition)
    #         set GM.PropManSubscriptions = for:
    #             Index->PropManipulator:GM.PropManipulators
    #             Target:=GM.Targets[Index]
    #         do:
    #             PropManipulator.DamagedEvent.Subscribe(propman_event_handler{Indice:=Index,Target:=Target,GameManagerDevice:=GM,Obj:=Obj}.OnPropDamaged)
        
    #         #SAgent.RemoveOverlay(Overlay)
   

    ################ Reemplazado por UpdateFavoritesScenarios###############
    ########################################################################

     # UpdateFavoriteScenario(Action:string,ScenarioName:string):void=
    #     Print("Estamos actualizando el Favorite Scenario dentro del MainUI, the Action we got {Action}", ?Duration:=6.0)
    #     State:=if(Action="Remove") then false else true
    #     UpdateFavoriteButton(State)
    #     if:
    #         Action="Remove"
    #         Button:=AuxiliarFavorite[ScenarioName]?
    #         IndexButton:=FavoriteButtons.Find[Button]
    #         Print("We found the Scenario in MainUI", ?Duration:=6.0)
    #         set AuxiliarFavorite[ScenarioName] = false
    #         NewArray:=FavoriteButtons.RemoveElement[IndexButton]
    #         Print("MainUI Old FavoriteButtons Size {NewArray.Length} New Size {FavoriteButtons.Length}", ?Duration:=6.0)
    #         set FavoriteButtons = NewArray
    #         #Mejorar de que cuando cambie de pestaña pues agregamos el cambio para que despues no aparezca en la parte de abajo 
    #     else:
    #         NewFavorite:=button_quiet{DefaultText:=Text("{ScenarioName}")}
    #         set FavoriteButtons +=array{NewFavorite}
    #         if(Function:=SubscribeButtons?,set AuxiliarFavorite["{ScenarioName}"]=option{NewFavorite}) then Function(array{NewFavorite})
    ################# Old Navigation#######################


#     TabScenarios(Wdata:widget_message):void=
#         Wdata.Source.SetVisibility(widget_visibility.Collapsed)
#         if(BFav:=NavigationButtons[1]){BFav.SetVisibility(widget_visibility.Visible)}
#         CurrenTab(Tab.TheScenarios)

#     TabFavorite(Wdata:widget_message):void=
#         Wdata.Source.SetVisibility(widget_visibility.Collapsed)
#         if(BFav:=NavigationButtons[0]){BFav.SetVisibility(widget_visibility.Visible)}
#         CurrenTab(Tab.MyFavorites)
    
#     var NavigationButtons:[]button_quiet=array{}


#     CurrenTab(tab:Tab):void=
#         case(tab):
#             Tab.TheScenarios=>
#                 StackBoxSlotsVisibility(SBSFavorite,widget_visibility.Collapsed)
#                 ShowOverlaySlots(Overlay)
#                 OverlaySlotsVisibility(ScenarioPanel,widget_visibility.Collapsed)
#                 set HideHAS = false
#             Tab.MyFavorites=>
#                 StackBoxSlotsVisibility(SBSFavorite,widget_visibility.Visible)
#                 HideOverlaySlots(Overlay)
#                 OverlaySlotsVisibility(ScenarioPanel,widget_visibility.Collapsed)
#                 set HideHAS =true
#             Tab.MyRoutine=>
            

# Tab<public>:=enum:
#     TheScenarios
#     MyFavorites
#     MyRoutine

