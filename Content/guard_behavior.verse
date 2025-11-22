using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Characters }
using { /Fortnite.com/AI }
using { /Fortnite.com/AI/movement_types }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Random }
using { /Verse.org/Colors }
using {player_module.ui_module} #Temp
using { /Verse.org/Colors/NamedColors }

my_debug_draw_channel := class(debug_draw_channel) {}
my_debug_draw_channel2 := class(debug_draw_channel) {}

zone:=enum:
    Free
    LeftHalf
    RightHalf
    UpperHalf
    LowerHalf

target := class:
    Agent: agent
    FC: fort_character

guard_behavior:=class():
    var IsEnabled : logic = true

    var GridMinX:float=0.0
    var GridMinY:float=0.0
    var GridMaxX:float=0.0
    var GridMaxY:float=0.0
    var CurrentGridPos:vector3=vector3{}

    var ActivateGrid:logic = false ##Temp

    var Agent : agent
    var Character : fort_character
    var Focus:focus_interface
    var Navigatable:navigatable

    # var TargetGridPos:tuple(int,int) = (0,0)
    # var GuardGridPos:tuple(int,int) = (0,0)
    # var FailedGridPos:tuple(int,int) = (0,0)

    var HasTarget:?target = false
    var PlayerDetected:logic=false

    StoreGrid(AgentT:agent,FC:fort_character):void=
        if(ActivateGrid = false) 
        then :
            set ActivateGrid = true
            GetCenterPosition(Character.GetTransform().Translation)
            set HasTarget = option{
                target{
                    Agent:=AgentT
                    FC:=FC
                }
            }
            spawn:
                MaintainFocusToTarget()
            DrawCharacterGrid()
          
    OnAlerted(TargetAgent: agent, TargetFC: fort_character):void=
        set PlayerDetected = true
        StoreGrid(TargetAgent,TargetFC)


    OnTargetLost(TargetAgent:agent):void=
        set PlayerDetected = false

    PalRace(FortCharacter: fort_character)<suspends>:void= ##############################
        Sleep(4.0)
        if(FortAgent:=FortCharacter.GetAgent[]):
            Print("Iniciando el race papanclas", ?Duration:=6.0)
            race:
                MoveZigZagEscalera(FortCharacter)
                Focus.MaintainFocus(FortAgent)

    MaintainFocusToTarget()<suspends>:void=
        if(Target:=HasTarget?):
            Focus.MaintainFocus(Target.Agent)

    MoveZigZagEscalera(FortCharacter: fort_character)<suspends>:void=
        Print("Moviendome en zig zag", ?Duration:=6.0,?Color:=Blue)
        loop:
            # Print("Va de nuevo", ?Duration:=6.0)
            GuardTranslation := Character.GetTransform().Translation
            TargetTranslation := FortCharacter.GetTransform().Translation
            Direction :=  TargetTranslation - GuardTranslation
            if:
                Character.IsActive[]
                FortCharacter.IsActive[]
                UnitVector := vector3{X:= Direction.X, Y := Direction.Y, Z := 0.0}.MakeUnitVector[]
            then:
                RotateDir:=GetRandomInt(0,1) #0 izquierda (rotacion positiva left-handed) 1 derecha
                RotateDegrees := if(RotateDir = 0): 
                    GetRandomFloat(25.0, 90.0)
                else: #1 
                    GetRandomFloat(-25.0, -90.0)

                RotateRadians := DegreesToRadians(RotateDegrees)
                Rotator := MakeRotation(vector3{X:= 0.0, Y:= 0.0, Z:=1.0}, RotateRadians)
                MoveDistance := GetRandomFloat(100.0, 700.0) #Se tendra que modificar????????

                # Print("Move Distance {MoveDistance}", ?Duration:=6.0)
                MoveDir := Rotator.RotateVector(UnitVector) * vector3{X := MoveDistance, Y := MoveDistance, Z := 0.0} #return vector3
                Destination := CheckLimits(GuardTranslation + MoveDir)
                NavTarget := MakeNavigationTarget(Destination)
                #1.5 a 1.7 para el mas tryhard
                MovementSpeed := GetRandomFloat(1.5, 1.7) #3 posibles velocidades, puede dar decimales 1.53 1.58
                Navigatable.SetMovementSpeedMultiplier(MovementSpeed)
                Result:=Navigatable.NavigateTo(NavTarget, ?MovementType := Running,?ReachRadius:=5.0)
                if(Result <> navigation_result.Reached):
                    Print("Navigation Failed", ?Duration:=6.0)
                    CheckNavigationFailed(Destination)
                    set TimesStuck += 1
                    Print("SUMANDOLE AL STUCK EL NUEVO VALOR ES {TimesStuck}", ?Duration:=6.0,?Color:=Red)
                else if(Result = navigation_result.Reached):
                    set TimesStuck = 0

            # Print("Se termino el looooooooooooooooooooooooooooooooooooooooooooooooooooooop", ?Duration:=6.0)

    var Escalar:float=70.0

    CheckNavigationFailed(Destination:vector3)<suspends>:void=
        if(Target:=HasTarget?):
            GuardPos:=Character.GetTransform().Translation
            Pos:=Target.FC.GetTransform().Translation
            DestinationGrid:=GetSubcellXYIndicesFromPosition(Destination)
            TargetGridPos := GetSubcellXYIndicesFromPosition(Pos)
            GuardGridPos := GetSubcellXYIndicesFromPosition(GuardPos)
            Print("Destination Grid {DestinationGrid(0)},{DestinationGrid(1)}", ?Duration:=6.0)
            Print("Target Grid {TargetGridPos(0)},{TargetGridPos(1)}, Height:{Pos.Z}", ?Duration:=6.0)
            Print("GuardGridPos  {GuardGridPos(0)},{GuardGridPos(1)}, Height {GuardPos.Z}", ?Duration:=6.0)
            PossibleZones:=EvaluatePossibleZones(TargetGridPos,GuardGridPos)
            #Posible Bodyblock entonces no hay escalera 
            Print("Zonas encontradas {PossibleZones.Length}", ?Duration:=6.0)
            PrintZones(PossibleZones)

            #Se ha quedado pillado varias veces y no es por bodyblock
            if:
                TimesStuck = 3 and BodyBlockDetected = false
                Distance(PosStuck,Character.GetTransform().Translation) <= 30.0
            then:
                Print("#####################################################", ?Duration:=6.0,?Color:=Red)
                Print("#####################################################", ?Duration:=6.0,?Color:=Red)
                Print("Se ha quedado pilladoo 3 veces, fixing stuck guardd", ?Duration:=6.0,?Color:=Red)
                Print("#####################################################", ?Duration:=6.0,?Color:=Red)
                Print("#####################################################", ?Duration:=6.0,?Color:=Red)
                FixStuckGuard()
                set TimesStuck = 0

            else if(BodyBlockDetected?):
                set BodyBlockDetected = false
                Print("Regresando a Bodyblock False", ?Duration:=6.0)
                PrintCurrentZone(CurrentStairZone)
                
            else if(PossibleZones.Length = 0):
                Print("No hay escaleras", ?Duration:=6.0)
                set CurrentStairZone = zone.Free

            else:
                Print("Determinando la orientacion de la escalera", ?Duration:=6.0)
                GetStairOrientation(PossibleZones,DestinationGrid,GuardGridPos)

    PrintZones(PossibleZones:[]zone):void=
        Print("Vamos a indicar las zonas encontradas ok...", ?Duration:=6.0)
        if(Zona1:=PossibleZones[0]):
            Print("Zona 1 encontrada {}", ?Duration:=6.0)
            PrintCurrentZone(Zona1)
        if(Zona2:=PossibleZones[1]):
            Print("Zona 2 encontrada ", ?Duration:=6.0)
            PrintCurrentZone(Zona2)

    #Inicializamos con que se puede mover libremente en el grid
    var CurrentStairZone: zone = zone.Free 
    var BodyBlockDetected:logic=false

    LimitInf:[]int=array{0,1}
    LimitSup:[]int=array{2,3}

    # Se llamara cada vez que este Navigation Result <> Reached
    ###############
    ############### OPTIMIZARLO DESPUES ES MENOS COSTOSO HACER UNA COMPARACION DIRECTA QUE USAR .FIND[]
    ##############

    EvaluatePossibleZones(TargetGridPos:tuple(int,int),GuardGridPos:tuple(int,int))<suspends>:[]zone=
        var PossibleZones:[]zone = array{}
        isHeightValid:=CheckHeightRamp() #true o false
        #Se esta evaluando de acuerdo a la foto de referencia en el documento y ahi explica el significado de las posiciones
        if(IsBodyBlock[]):
            Print("BodyBlock detectado lo siento seguiras con la misma zona", ?Duration:=6.0)
            set BodyBlockDetected = true
            return array{}

        if(PlayerDetected?):
            Print("Jugador en la mira mientras evaluamos la zona", ?Duration:=6.0)
            #Evaluamos Eje X es decir las filas   0 - 1
                #izquierda a derecha <- limite
            if((LimitInf.Find[TargetGridPos(0)] and LimitInf.Find[GuardGridPos(0)] and isHeightValid?) or 
            (LimitInf.Find[TargetGridPos(0)] and GuardGridPos(0) = 2 and (not isHeightValid?)) or  #Altura no valida
            (TargetGridPos(0) = 2 and LimitInf.Find[GuardGridPos(0)] and isHeightValid?) or 
            (TargetGridPos(0) = 2 and GuardGridPos(0) = 2 and (not isHeightValid?))): #Altura no valida
                Print("izquierda a derecha <- limite  | LEFTHALF", ?Duration:=6.0)
                set PossibleZones +=array{zone.LeftHalf}

                #derecha a izquierda <- limite  2 - 3
            if((LimitSup.Find[TargetGridPos(0)] and LimitSup.Find[GuardGridPos(0)] and isHeightValid?) or 
            (LimitSup.Find[TargetGridPos(0)] and GuardGridPos(0) = 1 and (not isHeightValid?)) or  #Altura no valida
            (TargetGridPos(0) = 1 and LimitSup.Find[GuardGridPos(0)] and isHeightValid?) or 
            (TargetGridPos(0) = 1 and GuardGridPos(0) = 1 and (not isHeightValid?))): #Altura no valida
                Print("derecha a izquierda <- limite | RIGHTHALF", ?Duration:=6.0)
                set PossibleZones +=array{zone.RightHalf}

            #Evaluamos Eje Y es decir las columnas
                #Abajo hacia arriba <- limite
            if((LimitSup.Find[TargetGridPos(1)] and LimitSup.Find[GuardGridPos(1)] and isHeightValid?) or 
            (LimitSup.Find[TargetGridPos(1)] and GuardGridPos(1) = 1 and (not isHeightValid?)) or #Altura no valida
            (TargetGridPos(1) = 1 and LimitSup.Find[GuardGridPos(1)] and isHeightValid?) or
            (TargetGridPos(1) = 1 and GuardGridPos(1) = 1 and (not isHeightValid?))): #Altura no valida
                Print("Abajo hacia arriba <- limite | LOWER HALF", ?Duration:=6.0)
                set PossibleZones +=array{zone.LowerHalf}

                #Arriba hacia abajo <- limite
            if((LimitInf.Find[TargetGridPos(1)] and LimitInf.Find[GuardGridPos(1)] and isHeightValid?) or 
            (LimitInf.Find[TargetGridPos(1)] and GuardGridPos(1) = 2 and (not isHeightValid?)) or  #Altura no valida
            (TargetGridPos(1) = 2 and LimitInf.Find[GuardGridPos(1)] and isHeightValid?) or 
            (TargetGridPos(1) = 2 and GuardGridPos(1) = 2 and (not isHeightValid?))): #Altura no valida
                Print("Arriba hacia abajo <- limite | UPPERHALF", ?Duration:=6.0)
                set PossibleZones +=array{zone.UpperHalf}
        
        return PossibleZones

    IsBodyBlock()<transacts><decides>:void= #Approved
        PlayerPos:=HasTarget?.FC.GetTransform().Translation
        GuardPos:=Character.GetTransform().Translation   
        Dist:=Distance(PlayerPos,GuardPos)
        Print("La distasncia evaluada en el bodyblock es {Dist}", ?Duration:=6.0)
        if(Dist <= 77.0): # 64.10 es que esta lo mas pegado posible #pero hice block tambien con 74.0
        else false? #Forzamos a que falle

    #Verifica si excede o no los limites de altura en la rampa
    CheckHeightRamp():logic= 
        Height:=Character.GetTransform().Translation.Z
        if(Height <=293.13):
            true 
        else false

    GetStairOrientation(PossibleZones:[]zone,DestinationGrid:tuple(int,int),GuardGrid:tuple(int,int))<suspends>:void=
        Print("Ahorita veremos en que posicion esta la escalera tu tranquilo y yo nerviosin24", ?Duration:=6.0)
        if:
            PossibleZones.Length = 1
            Zone:=PossibleZones[0]
        then:
            PrintCurrentZone(Zone,?AddText:="unica que se encontro")
            set CurrentStairZone = Zone
            return

        if(Zone1:=PossibleZones[0],Zone2:=PossibleZones[1]):
            Print("Hay dos zonas haremos los calculos necesarios para determinarla", ?Duration:=6.0)
            ResultZ1:=CheckIfInZone(Zone1,DestinationGrid)
            ResultZ2:=CheckIfInZone(Zone2,DestinationGrid)

            if(ResultZ1 = false and ResultZ2 = false):
                Print("Hay un conflicto no hemos determinado exactamente a que zona de las 2 pertenece se hara unos calculos extras", ?Duration:=6.0)
                ResultNavZ1:=ResolveZoneConflict(Zone1,Zone2)
                #Si Nav es reached pertenece a la segunda zona (porque nos dirigimos a una posicion (x,y) que pertenece a la segunda zona pero inalcanzable para la primera)
                if(ResultNavZ1?):
                    set CurrentStairZone = Zone2
                else set CurrentStairZone = Zone1
                
            else if(ResultZ1? and ResultZ2?) then Print("JAMAS PENSE QUE ESTO PASARIAAAAAAAAAAAAAA ####################################################################", ?Duration:=6.0)
            #Evaluamos cuando la posicion pertenece a una u otra zona en sus rangos respectivos
            #Si pertenece a esa zona se descarta (porque es donde fallo) ####################################
            else if(ResultZ1?):
                set CurrentStairZone = Zone2
            else:
                set CurrentStairZone = Zone1

        set PosStuck = Character.GetTransform().Translation
        PrintCurrentZone(CurrentStairZone,?AddText:="resultante despues de finalizar el determinar la orientacion de la escalera actual es")
    
    ResolveZoneConflict(EvalZone:zone, TargetZone:zone)<suspends>:logic=
        PrintCurrentZone(EvalZone,?AddText:="a evaluar en el conflicto")
        TargetGridPos:=GetSubCellTargetZone(EvalZone,TargetZone)
        TargetX:=TargetGridPos(0)
        TargetY:=TargetGridPos(1)
        Print("TargetGrid Pos {TargetX},{TargetY}", ?Duration:=6.0)
        TargetPos:=GetWorldPositionFromSubcell(TargetX,TargetY)

        RNav:=NavigateGuardTo(TargetPos)

        if(RNav = navigation_result.Reached):
            Print("Navegacion fue todo un exito, entonces pertenece a la Zona 2", ?Duration:=6.0)
            true 
        else:
            Print("Navegacion fallida, entonces pertenece a la zona 1 que evaluamos", ?Duration:=6.0)
             false
        
    #Verifica si el destino pertenece a la zona indicada
    CheckIfInZone(Zone:zone,DestinationGrid:tuple(int,int))<suspends>:logic=
        Print("Verificaremos CheckIfInZone Function", ?Duration:=6.0)
        Row := DestinationGrid(0)  # 0..3
        Col := DestinationGrid(1)  # 0..3
        Axis:=DetermineAxisToEvaluate(Zone)
        Range:=GetHalfRange(Zone)
        #Minimo y maximo del rango
        MinR:=Range(0)
        MaxR:=Range(1)
        PrintCurrentZone(Zone)
        
        if:
            Axis = "row"
            Row < 5  # Que puede estar en la posicion 0,1,2,3 del eje X (row)
            Col >=MinR
            Col <=MaxR
        then:
            Print("Pertenece a esa zona", ?Duration:=6.0)
            true

        else if:
            Axis = "col"
            Col < 5 # Que puede estar en la posicion 0,1,2,3 del eje Y (col)
            Row >=MinR
            Row <=MaxR
        then:
             Print("Pertenece a esa zona", ?Duration:=6.0)
            true

        else:
             Print("NO pertenece a esa zona", ?Duration:=6.0)
            false

    DetermineAxisToEvaluate(Zone:zone):string=
        #Determina el eje a evaluar basándose en la zona.
        #Es decir que nos indicara que se evaluara todos los indices del Grid en ese Axis(0,1,2,3)
        case(Zone):
            zone.UpperHalf=>
                "row"
            zone.LowerHalf=>
                "row"
            zone.LeftHalf=>
                "col"
            zone.RightHalf=>
                "col"
            zone.Free=>
                ""
    GetHalfRange(Zone:zone):tuple(int,int)=
        #Usado para determinar si pertenece a esa Zona (Condicion 1)
        #Else seriaa zone.LowerHalf y zone.RightHalf
        #if(Zone = zone.UpperHalf or Zone = zone.LeftHalf) then (0,1) else (2,3)
        case(Zone):
            zone.UpperHalf=>
                (0,1)
            zone.LowerHalf=>
                (2,3)
            zone.LeftHalf=>
                (0,1)
            zone.RightHalf=>
                (2,3)
            zone.Free=>
                (-1,-1)

    #Zona a evaluar y la zona destino
    #"Evaluacion Para Nav"
    GetSubCellTargetZone(EvalZone:zone,TargetZone:zone):tuple(int,int)=
           case(EvalZone):
            zone.UpperHalf=>
                #Else -> RightHalf
                if(TargetZone = zone.LeftHalf) then (GetRandomInt(0,1),3) else (GetRandomInt(2,3),3)
            zone.LowerHalf=>
                #Else -> RightHalf
                if(TargetZone = zone.LeftHalf) then (GetRandomInt(0,1),0) else (GetRandomInt(2,3),0)
            zone.LeftHalf=>
                #Else -> UpperHalf
                if(TargetZone = zone.LowerHalf) then (3,GetRandomInt(2,3)) else (3,GetRandomInt(0,1))
            zone.RightHalf=>
                #Else -> UpperHalf
                if(TargetZone = zone.LowerHalf) then (0,GetRandomInt(2,3)) else (0,GetRandomInt(0,1))
            zone.Free=>
                (-1,-1)

         
    NavigateGuardTo(Position:vector3)<suspends>:navigation_result=
        Print("Navegando a la nueva posicion {Position}", ?Duration:=6.0)
        NavTarget := MakeNavigationTarget(Position)
        MovementSpeed := GetRandomFloat(1.5, 1.7) #
        Navigatable.SetMovementSpeedMultiplier(MovementSpeed)
        Navigatable.NavigateTo(NavTarget, ?MovementType := Running,?ReachRadius:=5.0)

    GetAdjustedLimits():tuple(float, float, float, float)=
        # Limites base normales
        var XMin:float = GridMinX
        var XMax:float = GridMaxX
        var YMin:float = GridMinY
        var YMax:float = GridMaxY

        # Offset que aplicarás SOLO al límite correspondiente
        Offset:float = 256.0     # 176 centro cuadricula + 80 offset para escalera asi da Nav = Reached

        if(CurrentStairZone = zone.LeftHalf): #80 por ciento
            set XMax = XMax - Offset

        else if(CurrentStairZone = zone.RightHalf):
            set XMin = XMin + Offset

        else if(CurrentStairZone = zone.UpperHalf):
            set YMax = YMax - Offset

        else if(CurrentStairZone = zone.LowerHalf):
            set YMin = YMin + Offset

        # Todos los demás límites quedan tal cual, aqui seria zone.Free
        return (XMin, XMax, YMin, YMax) 

    CheckLimits(Destination:vector3):vector3=
        var Output:vector3 = Destination

        Result:=GetAdjustedLimits()
        XMin:=Result(0)
        XMax:=Result(1)
        YMin:=Result(2)
        YMax:=Result(3)

        if(Output.X < XMin):
            set Output.X = XMin

        else if(Output.X > XMax): 
            set Output.X = XMax

        if(Output.Y < YMin): 
            set Output.Y = YMin

        else if(Output.Y > YMax): 
            set Output.Y = YMax

        Output
            
    var GridMinX_T : float = 0.0
    var GridMinY_T : float = 0.0

    #SIEMPRE USAR FLOOR PARA EL CALCULO DE LA SUBCELDAS
    GetSubcellXYIndicesFromPosition(Pos:vector3):tuple(int,int)=
        #Obtenemos el subindex de X y subindex de Y
        var IndexX:int=0
        var IndexY:int=0

        LocalX:=Pos.X - GridMinX_T
        LocalY:=Pos.Y - GridMinY_T
         #...128 es el tamaño de la subcelda. Estamos usando una cuadricula de 4x4 que mide 512.0
        if(SubIndexX:=Floor[LocalX/128.0],SubIndexY:=Floor[LocalY/128.0]):
            set IndexX = SubIndexX
            set IndexY = SubIndexY

        IndexX,IndexY

    GetWorldPositionFromSubcell(SubX:int, SubY:int):vector3 =
        SubcellSize := 128.0  # 512 / 4
        WorldX := GridMinX_T + SubX * SubcellSize + (SubcellSize / 2.0)
        WorldY := GridMinY_T + SubY * SubcellSize + (SubcellSize / 2.0)

        return vector3{X:=WorldX, Y:=WorldY, Z:=85.150}


    GetCenterPosition(Position:vector3):void=
        DebugDraw:debug_draw = debug_draw{Channel := my_debug_draw_channel2}
        DebugDraw.Clear()
        var CenterPosition:vector3=vector3{}
        if(CellX:=(Round[Position.X/512.0]) *512.0,CellY:=(Round[Position.Y/512.0]) *512.0):
            set CenterPosition = vector3{X:=CellX,Y:=CellY,Z:=85.150}
            Print("Center Position Real {CenterPosition}", ?Duration:=6.0,?Color:=Red)

            set GridMinX_T = CenterPosition.X - 256.0  
            set GridMinY_T = CenterPosition.Y - 256.0

            #Limite es 256 pero lo haremo un poco menos para que no tire blocked => lo que equivale a 100 unidades menos  "156" nunca paro | 80 unidades equivale a "176" que tambien funciona
            set GridMinX = CenterPosition.X - 176.0  
            set GridMinY = CenterPosition.Y - 176.0
            
            set GridMaxX = CenterPosition.X + 176.0
            set GridMaxY = CenterPosition.Y + 176.0

            Start:=vector3{X:=GridMinX_T,Y:=CenterPosition.Y,Z:=85.0}
            StartMinY:=vector3{X:=CenterPosition.X,Y:=GridMinY_T,Z:=85.0}

            # DebugDraw.DrawArrow(Start, Start + vector3{X:=200.0,Y:=0.0,Z:=0.0}, ?ArrowSize:=10.0, ?Color:=Blue, ?Thickness:=10.0, ?DrawDurationPolicy:=debug_draw_duration_policy.Persistent)
            # DebugDraw.DrawArrow(StartMinY, StartMinY + vector3{X:=0.0,Y:=200.0,Z:=0.0}, ?ArrowSize:=10.0, ?Color:=Red, ?Thickness:=10.0, ?DrawDurationPolicy:=debug_draw_duration_policy.Persistent)
            for(IndexX:=0..3):
                for(IndexY:=0..3):
                    IndeX:=if(IndexX = 0) then 0.0 else IndexX * 1.0
                    IndeY:=if(IndexY = 0) then 0.0 else IndexY * 1.0
                    CenterX:= GridMinX_T + (IndeX + 0.5) * 128.0
                    CenterY:= GridMinY_T + (IndeY + 0.5) * 128.0
                    BoxPosition:=vector3{X:=CenterX,Y:=CenterY,Z:=85.150}
                    BoxColor := GetSubCellColor(IndexX, IndexY)
                    DebugDraw.DrawBox(
                        BoxPosition,
                        rotation{},
                        ?Extent := vector3{X := 64.0, Y := 64.0, Z := 64.0},
                        ?Color := BoxColor,
                        ?Thickness := 2.0,
                        ?DrawDurationPolicy := debug_draw_duration_policy.Persistent
                    )
 

    ########################################################################
    ############## UTILIDAD Y FUNCIONES NO USADAS #########################
    ########################################################################
    # Draws a colored grid around the fort_character's position

    var TimesStuck:int=0
    var PosStuck:vector3=vector3{}
    DebugPos(FailedPos:vector3):void=
        Print("Esta es la posicion que disque fallo {FailedPos}", ?Duration:=6.0)
        PosFixed:=CheckLimits(FailedPos)
        Print("Ahorita esta es la posicion verificada por los limites {PosFixed}", ?Duration:=6.0)
        if:
            TimesStuck = 2
            Print("Vamos a teletransportarlo al mismo luegar doonde esta talvez se arregla xD", ?Duration:=6.0)
            Character.TeleportTo[FailedPos,rotation{}]
        then:
            Print("Listo teletransportado prueba nuevamente moverlo", ?Duration:=6.0)
        else:
            set TimesStuck +=1
            Print("Se ha quedado pilladoo eeeee, estodo un loquillo. Veces pillado:{TimesStuck}", ?Duration:=6.0)
            


    PrintDistancePlayerToGuard():void=
        if(FC:=HasTarget?.FC):
            PlayerPos:=FC.GetTransform().Translation
            GuardPos:=Character.GetTransform().Translation
            Dist:= Distance(PlayerPos,GuardPos)
            Print("Distance betwen target and guard {Dist}", ?Duration:=6.0)
            if(IsBodyBlock[]):
                Print("Si hay bodyblock la distancia es {Dist}", ?Duration:=6.0)

    FixStuckGuard():void=
        RotGuard:=Character.GetTransform().Rotation
        Forward:=Character.GetViewRotation().GetLocalForward()
        PosPlayer:=Character.GetTransform().Translation + Forward * vector3{X:=Escalar,Y:=Escalar,Z:=0.0}
        if(Character.TeleportTo[PosPlayer,RotGuard]):
            Print("Teletransportado exitosamente a la posicion del jugador con escalar de {Escalar}", ?Duration:=6.0,?Color:=Green)
        else:
            Print("Fallo el teletransporte a la posicion del jugador", ?Duration:=6.0,?Color:=Red)


    PrintGridPos():void=
        set Escalar += 10.0
        Print("Se ha aumentado el escalar ahora tiene un valor de {Escalar}", ?Duration:=6.0)
        # if(Target:=HasTarget?):
        #     Pos:=Target.FC.GetTransform().Translation
        #     GuardPos:=Character.GetTransform().Translation
        #     TargetGridPos := GetSubcellXYIndicesFromPosition(Pos)
        #     GuardGridPos:=GetSubcellXYIndicesFromPosition(GuardPos)
        #     Dist:= Distance(Pos,GuardPos)
        #     Print("Current State Zone Debgug", ?Duration:=6.0)
        #     PrintCurrentZone(CurrentStairZone,?AddText:="Actual en el debug state zone")
        #     Print("Distance betwen target and guard {Dist}", ?Duration:=6.0)
        #     Print("Altura Guard {GuardPos.Z}", ?Duration:=6.0)
        #     Print("Target Grid {TargetGridPos(0)},{TargetGridPos(1)}", ?Duration:=6.0)
        #     Print("Guard Grid {GuardGridPos(0)},{GuardGridPos(1)}", ?Duration:=6.0)
        #     RotGuard:=Character.GetTransform().Rotation
        #     Forward:=Character.GetViewRotation().GetLocalForward()
        #     PosPlayer:=Character.GetTransform().Translation + Forward * vector3{X:=80.0,Y:=80.0,Z:=0.0}
        #     if(Character.TeleportTo[PosPlayer,RotGuard]):
        #         Print("Teletransportado exitosamente a la posicion del jugador", ?Duration:=6.0)
        #     else:
        #         Print("Fallo el teletransporte a la posicion del jugador", ?Duration:=6.0,?Color:=Red)
            

    TestTeleportToPos()<suspends>:void=
        TpFC(GetWorldPositionFromSubcell(0,0))
        Print("Posicion teletransportada 0,0", ?Duration:=6.0)
        Sleep(5.0)
        TpFC(GetWorldPositionFromSubcell(0,1))
        Print("Posicion teletransportada 0,1", ?Duration:=6.0)
        Sleep(5.0)
        TpFC(GetWorldPositionFromSubcell(1,0))
        Print("Posicion teletransportada 1,0", ?Duration:=6.0)
        Sleep(5.0)
        TpFC(GetWorldPositionFromSubcell(1,1))
        Print("Posicion teletransportada 1,1", ?Duration:=6.0)
        Sleep(5.0)
        TpFC(GetWorldPositionFromSubcell(2,0))
        Print("Posicion teletransportada 2,0", ?Duration:=6.0)
        Sleep(5.0)
        TpFC(GetWorldPositionFromSubcell(2,1))
        Print("Posicion teletransportada 2,1", ?Duration:=6.0)
        Sleep(5.0)

    TpFC(Pos:vector3)<suspends>:void=
        if:
            FC:=HasTarget?.FC
            FC.TeleportTo[Pos,rotation{}]

    DrawCharacterGrid():void =
        if (IsEnabled = false):
            return
 
        # Get character position
        Position := Character.GetTransform().Translation

         # Create debug draw instance with correct channel type
        DebugDraw:debug_draw = debug_draw{Channel := my_debug_draw_channel}
        DebugDraw.Clear()

        # Calculate base cell (512x512 grid)
        if (BaseCellX := Round[Position.X / 512.0], BaseCellY := Round[Position.Y / 512.0]):
            BaseX := BaseCellX * 512.0
            BaseY := BaseCellY * 512.0

            # Draw 4x4 grid of 128x128 boxes
            for (Row := 0..3):
                for (Col := 0..3):
                    BoxX := BaseX -192.0 + (Col * 128.0)   # Center of box
                    BoxY := BaseY -192.0 + (Row * 128.0)   # Center of box
                    BoxPosition := vector3{X := BoxX, Y := BoxY, Z := 85.0}
    
                    # Get color for this cell
                    BoxColor := GetSubCellColor(Row, Col)
    
                    # Draw the box with correct parameters
                    DebugDraw.DrawBox(
                        BoxPosition,
                        rotation{},
                        ?Extent := vector3{X := 64.0, Y := 64.0, Z := 64.0},
                        ?Color := Black,
                        ?Thickness := 2.0,
                        ?DrawDurationPolicy := debug_draw_duration_policy.Persistent
                    )
 
    # Helper function to get color for each cell
    GetSubCellColor(Row:int, Col:int):color =
        if (Row = 0 and Col = 0) { NamedColors.Red }
        else if (Row = 0 and Col = 1) { NamedColors.Green }
        else if (Row = 0 and Col = 2) { NamedColors.Green }
        else if (Row = 0 and Col = 3) { NamedColors.Green }
        else if (Row = 1 and Col = 0) { NamedColors.Blue }
        else if (Row = 1 and Col = 1) { NamedColors.Black }
        else if (Row = 1 and Col = 2) { NamedColors.Black }
        else if (Row = 1 and Col = 3) { NamedColors.Black }
        else if (Row = 2 and Col = 0) { NamedColors.White }
        else if (Row = 2 and Col = 1) { NamedColors.Gray }
        else if (Row = 2 and Col = 2) { NamedColors.Gray }
        else if (Row = 2 and Col = 3) { NamedColors.Gray }
        else if (Row = 3 and Col = 0) { NamedColors.Pink }
        else if (Row = 3 and Col = 1) { NamedColors.Red }
        else if (Row = 3 and Col = 2) { NamedColors.Red }
        else { NamedColors.Red }
  
    PrintCurrentZone(Zone:zone,?AddText:string=""):void=
        case(Zone):
            zone.UpperHalf=>
                Print("La zona {AddText} es UpperHalf", ?Duration:=6.0)
            zone.LowerHalf=>
                Print("La zona {AddText} es LowerHalf", ?Duration:=6.0)
            zone.LeftHalf=>
                Print("La zona {AddText} es LeftHalf", ?Duration:=6.0)
            zone.RightHalf=>
                Print("La zona {AddText} es RightHalf", ?Duration:=6.0)
            zone.Free=>
                Print("La zona {AddText} es Free", ?Duration:=6.0)

        # UpdateGridPos() :void =
    #     GuardPos:=Character.GetTransform().Translation
    #     if(Target:=HasTarget?):
    #         Pos:=Target.FC.GetTransform().Translation
    #         set TargetGridPos = GetSubcellXYIndicesFromPosition(Pos)
    #         set GuardGridPos = GetSubcellXYIndicesFromPosition(GuardPos)
    #     else Print("No existe un Target Disponible no se puede actualizar los grid positions", ?Duration:=6.0)

    # CheckLimitsEscalera(Destination:vector3):vector3=
    #     var Output:vector3=Destination
    #     #Posiciones de acuerdo a las coordinadas actuales (foto de referencia)
    #     #Derecha a izquierda / RightHalf
    #     if(Destination.X < GridMinX): # + 176 para ser el centro
    #         set Output.X = GridMinX   # 

    #     #Izquierda a derecha / LeftHalf
    #     else if(Destination.X > GridMaxX - 176.0): #-176 en el centro de la cuadricula (256)
    #         # 176 esta en el centro pero necesitamos un poquito menos 
    #         set Output.X = GridMaxX - 256.0 #-255 unidades se le resta | 80 unidades menos que el centro 256-176 
            
    #     #abajo hacia arriba / LowerHalf
    #     if(Destination.Y < GridMinY ): # + 176 para ser el centro
    #         set Output.Y = GridMinY 
          
    #     #arriba hacia abajo / UpperHalf
    #     else if(Destination.Y > GridMaxY ): #-176 para ser el centro
    #         set Output.Y = GridMaxY 

    #     Output

