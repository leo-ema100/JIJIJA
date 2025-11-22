
using { /Fortnite.com/Devices }
using {/Verse.org/Assets}
using {/Verse.org/Colors}
using {/Verse.org/Colors/NamedColors}
using {/UnrealEngine.com/Temporary/UI}
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Characters }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { player_module.ui_module }
using { player_module.debug_draw_module }
using {player_module.spatial_module} 
using { /Verse.org }
using { /Verse.org/Random }
using { /Fortnite.com/AI }
using { /Fortnite.com/AI/movement_types }
using { /Fortnite.com/AI }


# See https://dev.epicgames.com/documentation/en-us/uefn/create-your-own-device-in-verse for how to create a verse device.
# A Verse-authored creative device that can be placed in a level
RecreateMechanic := class(creative_device):
    @editable Shoot : input_trigger_device = input_trigger_device{}
    @editable AumentarYaw:button_device=button_device{}
    @editable DisminuirYaw:button_device = button_device{}
    @editable AumentarPitch:button_device=button_device{}
    @editable DisminuirPitch:button_device = button_device{}
    DebugDraw:debug_draw = debug_draw{Channel := my_debug_draw}
  
    @editable Target:creative_prop=creative_prop{}
    @editable Bullet:creative_prop=creative_prop{}
    @editable Target2:creative_prop=creative_prop{}
    @editable Prop:creative_prop=creative_prop{}
    var SAgent:?agent=false
    var SFC:?fort_character=false
    var GuardAgent:?agent=false
    var CompensatePitchFactor:float=0.087
    var CompensateYawFactor:float=0.055

#Temp
    @editable Packo:guard_spawner_device=guard_spawner_device{}
    @editable RemoteManager:signal_remote_manager_device=signal_remote_manager_device{}
 
    # Runs when the device is started in a running game
    OnBegin<override>()<suspends>:void=
        # Shoot.PressedEvent.Subscribe(StageFortCharacter)
        SourceAgFc()
        # Crosshair()
        Packo.SpawnedEvent.Subscribe(InitGuard)
        Packo.AlertedEvent.Subscribe(OnAlerted)
        Packo.TargetLostEvent.Subscribe(OnTargetLost)
        RemoteManager.PrimarySignalEvent.Subscribe(MoveZigZagAI)
        RemoteManager.SecondarySignalEvent.Subscribe(PrintPosition)
  
        
        # AumentarYaw.InteractedWithEvent.Subscribe(IncreaseYaw)
        # DisminuirYaw.InteractedWithEvent.Subscribe(DecreaseYaw)
        # AumentarPitch.InteractedWithEvent.Subscribe(IncreasePitch)
        # DisminuirPitch.InteractedWithEvent.Subscribe(DecreasePitch)

    ############################# 
    ############################# Test Bot Movement
    ############################# 

    IsPressed(Agent:agent):void= Print("Se ha activado por el Agent el modulador de movement", ?Duration:=6.0)
    var IsGuardObj:?guard_behavior=false
    
    OnAlerted(Result: device_ai_interaction_result):void=
        if:
            TargetAgent := Result.Target?
            TargetFC := TargetAgent.GetFortCharacter[]
            GuardObject:=IsGuardObj?
            
        then:
            # spawn:
            #     GuardAi.HandleAlertedMovement(TargetAgent,TargetFC)
            GuardObject.OnAlerted(TargetAgent, TargetFC)#Original

    OnTargetLost(Result: device_ai_interaction_result):void=
        if:
            GuardAgentR := Result.Source?
            TargetAgent := Result.Target?
            GuardObj:=IsGuardObj?
        then:
            GuardObj.OnTargetLost(TargetAgent)
        else Print("Something went wrong in OnTargetLost", ?Duration:=6.0,?Color:=Gray)

    OriginPos:SpatialMath.vector3=SpatialMath.vector3{Forward:=-9572.0,Left:=-1550.0,Up:=0.0}
    
    ####### Hacemos que la IA al respawnear se quede quieta hasta recibir la señal ##### --1
    InitGuard(Agent:agent):void=
        set GuardAgent = option{Agent}
        if:
            Nav:=Agent.GetFortCharacter[].GetNavigatable[],FC:=Agent.GetFortCharacter[],Focus:=FC.GetFocusInterface[]
            set IsGuardObj = option{guard_behavior{
                Agent:= Agent,
                Character:=FC,
                Focus := Focus,
                Navigatable:=Nav

            }}
        then:
            FC.SetVulnerability(false)
            set OpNav = option{Nav}
            spawn:
                AwaitSignal(Nav)

    MoveZigZagAI(Agent:agent):void=
        if(GuardObj:=IsGuardObj?,FortCharacter:=Agent.GetFortCharacter[]):
            Print("Tenemos al bot ahorita lo movemos al zigzag jijiji", ?Duration:=6.0)
            spawn:
                GuardObj.MoveZigZagEscalera(FortCharacter)

    PrintPosition(Agent:agent):void=
        if(GuardObj:=IsGuardObj?,FortCharacter:=Agent.GetFortCharacter[]):
            Print("SI se mando a llamar ahorita se activara el movement", ?Duration:=6.0)
    
            GuardObj.PrintGridPos()
            # GuardObj.PrintDistancePlayerToGuard()
            # spawn:
            #     GuardObj.TestTeleportToPos()
            
    AwaitSignal(Nav:navigatable)<suspends>:void=
        Nav.Wait(?Duration:=5.0)
        
    ################################################################################### --1

    var SubCenters:[][]vector3=array{}

    TestCenter(Agent:agent):void=
        if(Nav:=OpNav?,FC:=Agent.GetFortCharacter[],RootGuardPos:=GuardAgent?.GetFortCharacter[].GetTransform().Translation):
            Destination:=FC.GetTransform().Translation
            Print("PositionPlayer {FC.GetTransform().Translation}", ?Duration:=6.0)

            # DebugDraw.DrawArrow(GuardTranslation, Destination,?Color:=Red,?DrawDurationPolicy:=debug_draw_duration_policy.Persistent,?Thickness:=4.0)
            # spawn:
            #     MoveToPlayer(Destination,Nav)

            # Print("PlayerPosition {FC.GetTransform().Translation}", ?Duration:=6.0)
            # # Print("Player Rotation {FC.GetTransform().Rotation}", ?Duration:=6.0)
            Position:=FC.GetTransform().Translation

            if(CellX:=(Round[Position.X/512.0]) *512.0,CellY:=(Round[Position.Y/512.0]) *512.0):
                Center:=vector3{X:=CellX,Y:=CellY,Z:=85.150}
                Print("El centro es este {Center}",?Duration:=6.0)
                Print("Distance del centro con el jogador {Distance(Center,Position)}", ?Duration:=6.0)
            
                  
                gridminX := Center.X -256.0
                gridminy := Center.Y - 256.0

                Print("Center X {Center.X}", ?Duration:=6.0)

                CellSize:=128.0 #Quiero dividir la celda 512 en 4 subceldas por eso 128.0

                set SubCenters =for(IndexX:=0..3):
                    for(IndexY:=0..3):
                        IndeX:=if(IndexX = 0) then 0.0 else IndexX * 1.0
                        IndeY:=if(IndexY = 0) then 0.0 else IndexY * 1.0
                        CenterX:= gridminX + (IndeX + 0.5) * CellSize
                        CenterY:= gridminy + (IndeY + 0.5) * CellSize
                        vector3{X:=CenterX,Y:=CenterY,Z:=85.150}

                spawn:
                    AllOne(Nav,RootGuardPos)

    AllOne(Nav:navigatable,RootGuardPos:vector3)<suspends>:void=

            NavAI(Nav,1,0,RootGuardPos)
            NavAI(Nav,1,1,RootGuardPos)
            NavAI(Nav,1,2,RootGuardPos)
            NavAI(Nav,1,3,RootGuardPos)
                
    NavAI(Nav:navigatable,row:int,col:int,RootGuardPos:vector3)<suspends>:void=
        Result:=Nav.NavigateTo(MakeNavigationTarget(GetPositionBySubCenters(row, col)),?ReachRadius:=0.0)
        Print("Position grid {row} {col}", ?Duration:=6.0)
        GetNavigationResult(Result)
        # Nav.Wait(?Duration:=3.0)
        Nav.NavigateTo(MakeNavigationTarget(RootGuardPos),?ReachRadius:=0.0)

    var offsetX:float=49.0
    GetPositionBySubCenters(Row:int,Col:int):vector3=
        C:vector3 = if(RowPos:=SubCenters[Row],Pos:=RowPos[Col]):
            Print("Eje X {Pos.X}, Eje X resta {Pos.X + offsetX}", ?Duration:=6.0)
            a:=Pos + vector3{X:=offsetX,Y:=0.0,Z:=00.0} 
            #50 Si agarraba
            #51 en las esquinas no funciona xd
            #52 solo en 1 funciono
            set offsetX +=1.0
            Print("New offset {offsetX}, utilizado {offsetX-1.0}", ?Duration:=6.0)
            a
        else vector3{}

          

    MoveToPlayer(Position:vector3,Nav:navigatable)<suspends>:void=
        # Print("Ok", ?Duration:=6.0)
        Nav.Wait(?Duration:=3.0)
        NavTarget:=MakeNavigationTarget(Position)
        Result:=Nav.NavigateTo(NavTarget, ?MovementType := Running)
        GetNavigationResult(Result)
         race:
            Nav.Wait(?Duration:=400.0)
            RemoteManager.SecondarySignalEvent.Await()


    MoveAI(Agent:agent):void= ##############################################################
        Print("Signal remote received", ?Duration:=6.0)
        # if(Guard:=GuardAgent?,Character:=Agent.GetFortCharacter[],GuardChara:=Guard.GetFortCharacter[],Focus:=GuardChara.GetFocusInterface[]):
        #     spawn:
        #         PalRace(Character,GuardChara,Focus)
            # spawn:
            #     InitTest(Character,GuardChara)
            # spawn:
            #     InitMovements(Guard,Focus,Agent)

    # PalRace(Character: fort_character,Guard:fort_character,Focus:focus_interface)<suspends>:void= ##############################
    #     GetCenterPosition(Character.GetTransform().Translation)
    #     if(Agent:=Character.GetAgent[]):
    #         race:
    #             MoveZigZagEscalera(Character,Guard)
    #             Focus.MaintainFocus(Agent)


    InitMovements(Guard:agent,Focus:focus_interface,Targ:agent)<suspends>:void=
        race:
            block:

                MoveGuardToAngle(Guard,0.0,700.0)

                MoveGuardToAngle(Guard,25.0,700.0)

                MoveGuardToAngle(Guard,-25.0,700.0) #foward

                MoveGuardToAngle(Guard,45.0,700.0) #foward

                MoveGuardToAngle(Guard,90.0,700.0) #foward
                MoveGuardToAngle(Guard,180.0,700.0) #foward
                MoveGuardToAngle(Guard,270.0,700.0) #foward
                MoveGuardToAngle(Guard,360.0,700.0) #foward
            block:
                Focus.MaintainFocus(Targ)
            block:
                RemoteManager.SecondarySignalEvent.Await()

    InitTest(Character:fort_character,GuardChara:fort_character)<suspends>:void=
        if:
            Focus:=GuardChara.GetFocusInterface[]
            Agent:=Character.GetAgent[]
        then:
            race:
                Focus.MaintainFocus(Agent)
                MoveZigZagEscalera(Character,GuardChara)
                


    MoveZigZagPattern(Character: fort_character,Guard:fort_character)<suspends>:void= ########################################################################
        Print("Moviendome en zig zag", ?Duration:=6.0,?Color:=Blue)
        
        loop:
            GuardTranslation := Guard.GetTransform().Translation
            TargetTranslation := Character.GetTransform().Translation
            Direction :=  TargetTranslation - GuardTranslation
            if:
                Guard.IsActive[]
                Character.IsActive[]
                Navigatable:=Guard.GetNavigatable[]
                UnitVector := vector3{X:= Direction.X, Y := Direction.Y, Z := 0.0}.MakeUnitVector[]
                #LookDirect:=Guard.GetViewRotation().GetLocalForward()

            then:
                RotateDir:=GetRandomInt(0,1) #0 izquierda (rotacion positiva left-handed) 1 derecha
                RotateDegrees := if(RotateDir = 0): 
                    GetRandomFloat(25.0, 90.0)
                else: #1 
                    GetRandomFloat(-25.0, -90.0)

                RotateRadians := DegreesToRadians(RotateDegrees)
                Rotator := MakeRotation(vector3{X:= 0.0, Y:= 0.0, Z:=1.0}, RotateRadians)
                # Print("Este sera la rotacion que se le aplicara al vector {Rotator}", ?Duration:=6.0)
                Print("La rotacion aplicada es {RotateDegrees}", ?Duration:=6.0)
                # Print("Distance con el jogador {Distance(Guard.GetTransform().Translation , Character.GetTransform().Translation)}", ?Duration:=6.0)
                MoveDistance := GetRandomFloat(100.0, 700.0) #Se tendra que modificar????????

                set PreviousRot = RotateDegrees
                set PreviousPos = GuardTranslation
                set GuardToPlayer = UnitVector
                set PMoveDistance = MoveDistance

                # Print("Move Distance {MoveDistance}", ?Duration:=6.0)
                MoveDir := Rotator.RotateVector(UnitVector) * vector3{X := MoveDistance, Y := MoveDistance, Z := 0.0} #return vector3
                Destination := CheckLimits(GuardTranslation + MoveDir)
                NavTarget := MakeNavigationTarget(Destination)
                #1.5 a 1.7 para el mas tryhard
                MovementSpeed := GetRandomFloat(1.5, 1.7) #3 posibles velocidades
                Print("MovementSpeed {MovementSpeed}", ?Duration:=6.0)
                # DebugDraw.DrawArrow(GuardTranslation, Destination,?Color:=Red,?Duration:=10.0,?Thickness:=4.0)
                # DebugDraw.DrawArrow(GuardTranslation, GuardTranslation + (UnitVector*MoveDistance),?Color:=Blue,?Duration:=10.0,?Thickness:=4.0)
                # DebugDraw.DrawArrow(GuardTranslation, S*MoveDistance,?Color:=Green,?Duration:=10.0,?Thickness:=4.0)
                Navigatable.SetMovementSpeedMultiplier(MovementSpeed)
                # Navigatable.Wait(?Duration:=3.0)
                Result:=Navigatable.NavigateTo(NavTarget, ?MovementType := Running)
                GetNavigationResult(Result)
                # if(Result<>navigation_result.Reached): #Obstaculo - Escalera o Bodyblock
                #     # Print("##############################", ?Duration:=6.0)
                #     # Print("##############################", ?Duration:=6.0)
                #     # Print("##############################", ?Duration:=6.0)
                #     DebugDraw.DrawArrow(GuardTranslation, Destination,?Color:=Red,?DrawDurationPolicy:=debug_draw_duration_policy.Persistent,?Thickness:=4.0)
                #     race:
                #         Navigatable.Wait(?Duration:=400.0)
                #         RemoteManager.SecondarySignalEvent.Await()
                #     DebugDraw.Clear()
                

    CheckBlockedNavigation(CurrentPos:vector3,Destination:vector3)<suspends>:void=
        Print("Checando eso ", ?Duration:=6.0)
        #Posicion actual del guard
        CurrentIndices:=GetSubcellXYIndicesFromPosition(CurrentPos)
        #Posicion destino del guard
        DestinationIndices:=GetSubcellXYIndicesFromPosition(Destination)
        #Posicion del Target
        TargetPos:=if(FC:=SFC?) then FC.GetTransform().Translation else vector3{}

        #Referencia imagen del grid

        #Evaluamos el Eje X |row 1
        if(CurrentIndices(0) = 1 ): 
            if(DestinationIndices(0) = 2):
                #RH 270°   | LH 90°
                #Izquierda a derecha (Izquierda es el mas bajo)

            #evaluamos col
        else if(DestinationIndices(1) <= 1): #0 y 1 col
            #RH 180°   | LH 180°
            #Rampa lower Y 3 max Y = 2 eje Y
            #### Evaluamos posicion del jugador que no este en la misma grid para descartar posible bodyblock
           
            if(IsBodyBlock[CurrentPos,TargetPos]):
                #tratamos de ir al destino otra vez porque existe la probabilidad que no sea por escalera si no simple bodyblock
            else:
                #Efectivamente es una escalera y cambiamos a este modo jijijij

            
        else if(DestinationIndices(1) >= 2): #2 y 3 col
            # 0°
            #Rampa lower Y 0 max Y = 1 eje Y

        else if(DestinationIndices(0) >= 2): #2 y 3 row
            #RH 270°   | LH 90°

        else if(DestinationIndices(0) <= 1): #0 y 1 row
            #RH 90°   | LH 270°  

    IsBodyBlock(GuardPos:vector3,TargetPos:vector3)<transacts><decides>:void=
        Print("Comprobando posible Bodyblock", ?Duration:=6.0)
        Distance(GuardPos,TargetPos) <100.0 #Modificar la distancia que tengan ambos aun no se cual es la correcta !!!!!!!!!!!!!!!
      
    MoveToAlternativeGrid(CurrentIndices:tuple(int,int), freedirect:int)<suspends>:void=
        #freedirect variable para determinar cual de los ejes (x (row), y(col)) se podra mover en las 4 posiciones
        #en donde 0 es row y 1 es col
        var NewRow:int=0
        var NewCol:int=0
        if(freedirect = 0):
            CurrentIndices(0)
        
        
    GetRandomNoLimitGridPos(CurrentIndex:int):int=
        #0 , 1 , 2 , 3
      
        if(CurrentIndex = 2):
            rand:=GetRandomInt(0,2)
            if(rand = 2) then 3 else rand
        else if(CurrentIndex = 1):
            rand:=GetRandomInt(0,3)
            if(rand = 1) then 3 else rand

        2


    GetSubcellXYIndicesFromPosition(Pos:vector3):tuple(int,int)=
        #Obtenemos el subindex de X y subindex de Y
        var IndexX:int=0
        var IndexY:int=0

        LocalX:=Pos.X - GridMinX
        LocalY:=Pos.Y - GridMinY

        if(SubIndexX:=Floor[LocalX/128.0],SubIndexY:=Floor[LocalY/128.0]): #...128 es el tamaño de la subcelda
            set IndexX = SubIndexX
            set IndexY = SubIndexY

        IndexX,IndexY

    MoveZigZagEscalera(Character: fort_character,Guard:fort_character)<suspends>:void=
        Print("Moviendome en zig zag", ?Duration:=6.0,?Color:=Blue)
        
        loop:
            GuardTranslation := Guard.GetTransform().Translation
            TargetTranslation := Character.GetTransform().Translation
            Direction :=  TargetTranslation - GuardTranslation
            if:
                Guard.IsActive[]
                Character.IsActive[]
                Navigatable:=Guard.GetNavigatable[]
                UnitVector := vector3{X:= Direction.X, Y := Direction.Y, Z := 0.0}.MakeUnitVector[]
                # LookDirect:=Guard.GetViewRotation().GetLocalForward()

            then:
                RotateDir:=GetRandomInt(0,1) #0 izquierda (rotacion positiva left-handed) 1 derecha
                RotateDegrees := if(RotateDir = 0): 
                    GetRandomFloat(25.0, 90.0)
                else: #1 
                    GetRandomFloat(-25.0, -90.0)

                RotateRadians := DegreesToRadians(RotateDegrees)
                Rotator := MakeRotation(vector3{X:= 0.0, Y:= 0.0, Z:=1.0}, RotateRadians)
                # Print("Este sera la rotacion que se le aplicara al vector {Rotator}", ?Duration:=6.0)
                # Print("La rotacion aplicada es {RotateDegrees}", ?Duration:=6.0)
                # Print("Distance con el jogador {Distance(Guard.GetTransform().Translation , Character.GetTransform().Translation)}", ?Duration:=6.0)
                MoveDistance := GetRandomFloat(100.0, 700.0) #Se tendra que modificar????????

                set PreviousRot = RotateDegrees
                set PreviousPos = GuardTranslation
                set GuardToPlayer = UnitVector
                set PMoveDistance = MoveDistance

                # Print("Move Distance {MoveDistance}", ?Duration:=6.0)
                MoveDir := Rotator.RotateVector(UnitVector) * vector3{X := MoveDistance, Y := MoveDistance, Z := 0.0} #return vector3
                Destination := CheckLimitsEscalera(GuardTranslation + MoveDir)
                NavTarget := MakeNavigationTarget(Destination)
                #1.5 a 1.7 para el mas tryhard
                MovementSpeed := GetRandomFloat(1.5, 1.7) #3 posibles velocidades, puede dar decimales 1.53 1.58
                # Print("MovementSpeed {MovementSpeed}", ?Duration:=6.0)
                # DebugDraw.DrawArrow(GuardTranslation, Destination,?Color:=Red,?Duration:=10.0,?Thickness:=4.0)
                # DebugDraw.DrawArrow(GuardTranslation, GuardTranslation + (UnitVector*MoveDistance),?Color:=Blue,?Duration:=10.0,?Thickness:=4.0)
                # DebugDraw.DrawArrow(GuardTranslation, S*MoveDistance,?Color:=Green,?Duration:=10.0,?Thickness:=4.0)
                Navigatable.SetMovementSpeedMultiplier(MovementSpeed)
                # Navigatable.Wait(?Duration:=3.0)
                Result:=Navigatable.NavigateTo(NavTarget, ?MovementType := Running,?ReachRadius:=5.0)
                GetNavigationResult(Result)
                if(Result<>navigation_result.Reached):
                    Print("##############################", ?Duration:=6.0)
                    Print("##############################", ?Duration:=6.0)
                    Print("##############################", ?Duration:=6.0)
                #     DebugDraw.DrawArrow(GuardTranslation, Destination,?Color:=Red,?DrawDurationPolicy:=debug_draw_duration_policy.Persistent,?Thickness:=4.0)
                #     race:
                #         Navigatable.Wait(?Duration:=400.0)
                #         RemoteManager.SecondarySignalEvent.Await()
                #     DebugDraw.Clear()
       

    # Helper function to convert angle (in degrees) to direction vector
    AngleToDirection(AngleDegrees : float) : vector3 =
        # Convert degrees to radians
        AngleRadians := DegreesToRadians(AngleDegrees)
        # Calculate direction vector (assuming X is forward)
        vector3{
            X := Cos(AngleRadians),
            Y := Sin(AngleRadians),
            Z := 0.0
        }
    var OpNav:?navigatable=false
    
    # Function to move guard to a specific angle
    MoveGuardToAngle(Guard : agent, AngleDegrees : float, MoveDistance : float,?Wait:float=0.0)<suspends> : void =
        Print("Movimiento {AngleDegrees} grados", ?Duration:=6.0)
       
        if:
            FortChar := Guard.GetFortCharacter[]
            Nav := FortChar.GetNavigatable[]
            CurrentPos := FortChar.GetTransform().Translation
        then:
            # Get direction vector from angle
            Direction := AngleToDirection(AngleDegrees)
            # Calculate target position
            TargetPos := CurrentPos + (Direction * MoveDistance)
            # Start navigation and wait for completion
            NavResult := Nav.NavigateTo(MakeNavigationTarget(TargetPos))
            DebugRotationFRU(FortChar.GetTransform().Rotation,"")
            
            # Handle navigation result
            case(NavResult):
                navigation_result.Reached => 
                    Print("Guard reached target position")
                    MoveToOriginPos(Nav)
                navigation_result.Interrupted => 
                    Print("Guard movement interrupted")
                    MoveToOriginPos(Nav,?HasFailed:=true)
                navigation_result.Blocked => 
                    Print("Guard movement blocked")
                    MoveToOriginPos(Nav,?HasFailed:=true)
                _ => Print("Guard movement failed")

            
            # Nav.Wait(?Duration:=Wait)

    MoveToOriginPos(Nav:navigatable,?HasFailed:logic=false)<suspends>:void=
        Print("Regresando", ?Duration:=6.0)
        FOriginPos:=LocationLUFToFRU(OriginPos)
        NavResult:=Nav.NavigateTo(MakeNavigationTarget(FOriginPos))
        if:
            HasFailed?
            PlayerPos:=SAgent?.GetFortCharacter[].GetTransform().Translation
            Print("La distancia limite es {Distance(PlayerPos,FOriginPos)}", ?Duration:=6.0)
        # Nav.Wait(?Duration:=1.0)


    ClearDrawEvent:event()=event(){}

    DrawCurrentGrid():void={}
        # spawn:
        #     MakeDebugBox(MinPos,MaxPos,Red,ClearDrawEvent)


    var GridMinX:float=0.0
    var GridMinY:float=0.0
    var GridMaxX:float=0.0
    var GridMaxY:float=0.0

    CheckLimits(Destination:vector3):vector3=
        var Output:vector3=Destination
        if(Destination.X < GridMinX ):
            set Output.X = GridMinX 

        else if(Destination.X > GridMaxX ):
            set Output.X = GridMaxX 
            
        if(Destination.Y < GridMinY ):
            set Output.Y = GridMinY 
          
        else if(Destination.Y > GridMaxY):
            set Output.Y = GridMaxY 

        Output


    CheckLimitsEscalera(Destination:vector3):vector3=
        var Output:vector3=Destination
        #Posiciones de acuerdo a las coordinadas actuales (foto de referencia)
        #Derecha a izquierda 
        if(Destination.X < GridMinX): # + 176 en el centro
            Print("---------------------------", ?Duration:=6.0)
            Print("Minimo en X ", ?Duration:=6.0)
            set Output.X = GridMinX   # +50 unidades del centro

        #Izquierda a derecha
        else if(Destination.X > GridMaxX - 176.0): #-176 en el centro de la cuadricula (256)
            Print("++++++++++++++++++++++", ?Duration:=6.0)
            Print("Maximo en X ", ?Duration:=6.0)
            set Output.X = GridMaxX - 255.0 #79 unidades menos que el centro = 158 unidades # -255 unidades se le resta
            
        #abajo hacia arriba
        if(Destination.Y < GridMinY ):
            Print("Minimo en Y ", ?Duration:=6.0) 
            set Output.Y = GridMinY 
          
        #arriba hacia abajo
        else if(Destination.Y > GridMaxY ):
            Print("Maximo en Y Este no deberia de saltar asi que tranqui dependiendo de la rotacion ahi si afecta este ya veremos jijiij", ?Duration:=6.0)
            set Output.Y = GridMaxY 

        Output

    GetCenterPosition(Position:vector3):void=
            var NewPosition:vector3=vector3{}
            if(CellX:=(Round[Position.X/512.0]) *512.0,CellY:=(Round[Position.Y/512.0]) *512.0):
                set NewPosition = vector3{X:=CellX,Y:=CellY,Z:=85.150}
                Print("Center Grid {NewPosition}", ?Duration:=6.0)
                DebugDraw.DrawPoint(NewPosition,?Thickness:=25.0)
                #Limite es 256 pero lo haremo un poco menos para que no tire blocked => lo que equivale a 100 unidades menos  "156" nunca paro | 80 unidades equivale a "176" que tambien funciona
                set GridMinX = NewPosition.X - 176.0  
                set GridMinY = NewPosition.Y - 176.0
                
                set GridMaxX = NewPosition.X + 176.0
                set GridMaxY = NewPosition.Y + 176.0

                DebugDraw.DrawPoint(vector3{X:=GridMinX,Y:=NewPosition.Y,Z:=NewPosition.Z},?Thickness:=25.0,?Color:=Red)
                DebugDraw.DrawPoint(vector3{X:=NewPosition.X,Y:=GridMinY,Z:=NewPosition.Z},?Thickness:=25.0,?Color:=Red)
                DebugDraw.DrawPoint(vector3{X:=GridMaxX,Y:=NewPosition.Y,Z:=NewPosition.Z},?Thickness:=25.0,?Color:=Green)
                DebugDraw.DrawPoint(vector3{X:=NewPosition.X,Y:=GridMaxY,Z:=NewPosition.Z},?Thickness:=25.0,?Color:=Green)
                Print("Listo se actualizaron los valores", ?Duration:=6.0)
                
    var PreviousPos:vector3=vector3{}
    var GuardToPlayer:vector3=vector3{}
    var PMoveDistance:float=0.0
    var PreviousRot:float=0.0



    GetNavigationResult(Result:navigation_result):void=
        if(Result = navigation_result.Reached):
            Print("Navigation Result Is Reached", ?Duration:=6.0)

        else if(Result = navigation_result.PartiallyReached):
            Print("Navigation Result Is PartiallyReached", ?Duration:=6.0)

        else if(Result = navigation_result.Interrupted):
            Print("Navigation Result Is Interrupted", ?Duration:=6.0)

        else if(Result = navigation_result.Blocked):
            Print("Navigation Result Is Blocked", ?Duration:=6.0)

        else if(Result = navigation_result.Unreachable):
            Print("Navigation Result Is Unreachable", ?Duration:=6.0)
    ##############################
    ##############################
    ##############################

    SourceAgFc():void=
        PlayerOne:=GetPlayspace().GetPlayers()
        if(Player:=PlayerOne[0],Agent:=agent[Player],FC:=Agent.GetFortCharacter[])
        {
            # FC.CrouchedEvent().Subscribe(Rerun)
            FC.SetVulnerability(false)
            set SAgent= option{Agent}
            set SFC = option{FC}
        }
    StageFortCharacter(Agent:agent):void=
        if(Character:=Agent.GetFortCharacter[]):
            Function(Character)


    
    var OffsetYaw:float=0.0
    var OffsetPitch:float=0.0
    IncreaseYaw(Agent:agent):void=
        Print("Aumentando el Yaw {CompensateYawFactor}", ?Duration:=6.0)
        set CompensateYawFactor +=0.001

        # Print("X", ?Duration:=6.0)
        # set OffsetYaw +=0.1
        #Print("Valor Yaw{OffsetYaw}", ?Duration:=6.0)
    DecreaseYaw(Agent:agent):void=
        Print("Disminuyendo el Yaw {CompensateYawFactor}", ?Duration:=6.0)
        set CompensateYawFactor -=0.001
        # Print("Y", ?Duration:=6.0)
        # set OffsetYaw -=0.1
        # Print("Valor Yaw{OffsetYaw}", ?Duration:=6.0)
            
    IncreasePitch(Agent:agent):void=
        Print("Aumentamos el Pitch {CompensatePitchFactor}", ?Duration:=6.0)
        set CompensatePitchFactor +=0.001


    DecreasePitch(Agent:agent):void=
        Print("Disminuyendo el Pitch {CompensatePitchFactor}", ?Duration:=6.0)
        set CompensatePitchFactor -=0.001
    
    
    Test(FC:fort_character)<suspends>:void=
        loop:
            Sleep(10.0)
            Pos:=FC.GetTransform().Translation
            Dis:=Distance(Pos,Target.GetTransform().Translation)
            Print("The distance between Target and player is {Dis}", ?Duration:=6.0)
            Forward:=FC.GetViewRotation().GetLocalForward()*Dis
            Aiming:=Pos +Forward
            Prop.MoveTo(Aiming,rotation{},1.0)
            Print("Player is aiming at position {Aiming}", ?Duration:=6.0)
            Print("Prop Position is {Prop.GetTransform().Translation}", ?Duration:=6.0)
            Print("Position of target {Target.GetTransform().Translation}", ?Duration:=6.0)

    var IncreaseN:float=0.0
 
    Function(Character:fort_character):void=
        PlayerPosition := Character.GetTransform().Translation 
        Forward:=Character.GetViewRotation().ApplyYaw(CompensateYawFactor).ApplyPitch(CompensatePitchFactor).GetLocalForward()*1800.0
        Print("Value CompensatePitchFactor {CompensatePitchFactor}", ?Duration:=6.0)
        Print("Value CompensateYawFactor {CompensateYawFactor}", ?Duration:=6.0)
        AdjustedAiming := PlayerPosition +Forward
        DebugDraw.DrawLine(PlayerPosition, AdjustedAiming, ?Color := NamedColors.Red, ?Duration := 10.0)



    TestingRotation(Character:fort_character)<suspends>:void= #Tienen la misma rotacion asi que podemos simplificar el antiguo codigo
        ################### Usando Rotation del Mundo############### No funciona 
        ########################################################################
        #GetViewRotation nos da axis y angle pero es distinto al transform rotation del jugador 
        Pos := Character.GetTransform().Translation 
        Forward:=Character.GetViewRotation().ApplyRoll(IncreaseN).GetLocalForward()*800.0
        YPR := Character.GetViewRotation().GetYawPitchRollDegrees()
        Print("Rotation Player GetViewRotation {Character.GetViewRotation()}", ?Duration:=6.0) #este nos da el axis y el angle
        Print("Axis with ViewRotation {Character.GetViewRotation().GetAxis()}", ?Duration:=6.0)
        Print("Angle with ViewRotation {Character.GetViewRotation().GetAngle()}", ?Duration:=6.0)
        Print("Rotation Player Normal {Character.GetTransform().Rotation}", ?Duration:=6.0)
        Print("Axis using Normal Rotation{Character.GetTransform().Rotation.GetAxis()}", ?Duration:=6.0)
        Print("Angle using Normal Rotation{Character.GetTransform().Rotation.GetAngle()}", ?Duration:=6.0)
        if(Yaw:=YPR[0],Pitch:=YPR[1],Roll:=YPR[2]):
            Print("Yaw {Yaw} , Pitch {Pitch} , Roll {Roll}", ?Duration:=6.0)
            Aiming:=Pos+Forward
        
            if(Target.TeleportTo[Pos+vector3{Z:=50.0},Character.GetViewRotation()]){}
            

            #Forward:=Character.GetViewRotation().ApplyYaw(0.055).ApplyPitch(0.087).GetLocalForward()*800.0


            DebugDraw.DrawLine(Pos , Aiming, ?Color:=NamedColors.Red,?Duration:=10.0)
            DebugDraw.DrawLine(Target.GetTransform().Translation, Target.GetTransform().Translation+Character.GetViewRotation().ApplyRoll(IncreaseN).GetLocalForward()*1800.0, ?Color:=NamedColors.Blue,?Duration:=10.0)
            #DebugDraw.DrawLine(Prop.GetTransform().Translation, Target.GetTransform().Translation+AdjustedAiming, ?Color:=NamedColors.Blue,?Duration:=30.0)






        ##############Funciona el 80%##################### #Si se mueve rapido el mouse tiende a fallar (Se arreglo colocandole el Sleep 0.1) y si mira muy arriba tambien
        # Sleep(0.1)
        # Pos := Character.GetTransform().Translation 
        # Dis:=Distance(Pos,Target2.GetTransform().Translation)
        # Forward := Character.GetViewRotation().GetLocalForward() * 400.0
        # Right := Character.GetViewRotation().GetLocalRight() * 42.0 
        # UP := Character.GetViewRotation().GetLocalUp() * 68.0
       
        # Expected:=Forward#+UP+Right
        # Print("Expected = {Expected}", ?Duration:=6.0)
        # AdjustedAiming := Pos + Expected
        
        # Target.MoveTo(AdjustedAiming,Character.GetViewRotation(),0.1)
        # DebugDraw.DrawLine(Pos, AdjustedAiming, ?Color:=NamedColors.Red,?Duration:=5.0)
        # DebugDraw.DrawLine(Prop.GetTransform().Translation, Prop.GetTransform().Translation+Prop.GetTransform().Rotation.GetLocalForward()*Dis, ?Color:=NamedColors.Blue,?DrawDurationPolicy := debug_draw_duration_policy.Persistent)


        #######################Aun no lo he implementado###################

        # # Calcula la nueva posición de Aiming
        # AdjustedAiming := Playerpos + Forward + Right + Up


        
        # Print("Position Prop {Target.GetTransform().Translation}", ?Duration:=6.0)
        # Print("Forward {Forward}", ?Duration:=6.0)
        # Print("Right {Right}", ?Duration:=6.0)
        # Print("UP {UP}", ?Duration:=6.0)
        # Print("Suma {AdjustedAiming}", ?Duration:=6.0)
        

        
        #Print("First Prop{Target.GetTransform().Translation}", ?Duration:=6.0)
        #Print("Second Prop{Prop.GetTransform().Translation}", ?Duration:=6.0)
        # Print("Rotation of Player {InitialRotation}", ?Duration:=6.0)
        # if(Prop.TeleportTo[InitialLocation,InitialRotation]){Print("Rotation of Prop {Prop.GetTransform().Rotation}", ?Duration:=6.0)}
        # ForwardPlayer := Character.GetViewRotation().GetLocalForward()
        # Print("Forward Player {ForwardPlayer}", ?Duration:=6.0)
        # Print("Forward Prop {Prop.GetTransform().Rotation.GetLocalForward()}", ?Duration:=6.0)
        # Print("##############################################################################", ?Duration:=6.0)
        # Print("##############################################################################", ?Duration:=6.0)

       
    # Crosshair():void= #Funciona perfectamente Colocarlo Both Center
    #     Print("Colocando el crosshair papanclas", ?Duration:=6.0)
    #     if(Agent:=SAgent?,Player:=player[Agent]):
    #         Overlay:overlay=overlay:
    #             Slots:=array:
    #                 Mira:=overlay_slot:
    #                     HorizontalAlignment:=horizontal_alignment.Center
    #                     VerticalAlignment:=vertical_alignment.Center
    #                     Widget:=texture_block:
    #                         DefaultImage:=Assets.Crosshair2
    #                         DefaultDesiredSize := vector2{X := 128.0, Y := 128.0}
    #         Player.AddOverlay(Overlay)

   
