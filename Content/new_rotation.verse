
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /Verse.org/SpatialMath }
using { /UnrealEngine.com/Temporary}
using {player_module.spatial_module} 
using { /Fortnite.com/AI }
using { /Fortnite.com/Characters }

# See https://dev.epicgames.com/documentation/en-us/uefn/create-your-own-device-in-verse for how to create a verse device.

# A Verse-authored creative device that can be placed in a level
new_rotation := class(creative_device):

    @editable TheRock:creative_prop=creative_prop{}
    @editable Gladiator:creative_prop=creative_prop{}
    @editable Packo:guard_spawner_device=guard_spawner_device{}


    # Runs when the device is started in a running game
    OnBegin<override>()<suspends>:void=
        # TODO: Replace this with your code
        Print("Hello, world!")
        Packo.SpawnedEvent.Subscribe(InitPacko)
        Sleep(5.0)
        Init()
    

    InitPacko(Agent:agent):void=
        Print("Packo spawneo", ?Duration:=6.0)
        if(A:=GetPlayspace().GetPlayers()[0],Target:=agent[A].GetFortCharacter[],	Leashable := Agent.GetFortCharacter[].GetFortLeashable[]):
            Print("Iniicara", ?Duration:=6.0)
            Leashable.SetLeashAgent(A, InnerRadius := 300.0, OuterRadius := 600.0)
            # spawn:
            #     MultipleRadius(Agent,Target.GetTransform().Translation)
        # PatrolCircle(Guard:agent, Center:SpatialMath.vector3, Radius:float, ?Points:int:=8, ?PauseTime:float:=1.0)<suspends>:void =


    MultipleRadius(Guard:agent,Center:SpatialMath.vector3)<suspends>:void=
        race:
            PatrolCircle(Guard,Center,5.0)
            Sleep(9.0)
        Print("Comenzando el radius de 10", ?Duration:=6.0)
        race:
            PatrolCircle(Guard,Center,10.0)
            Sleep(9.0)

    Init()<suspends>:void=
        #
        OriginalRot:=RotationFRUToLUF(TheRock.GetTransform().Rotation)
        ForwardVector:vector3 = vector3{Forward:=1.0}
        ForwardToLeft:rotation = MakeRotationFromEulerDegrees(0.0, 90.0, 0.0)
        LeftVector:vector3 = ForwardVector * ForwardToLeft	 #Unit Vector
        DebugLocation(LeftVector,"LeftVector")
        DebugLocation(LeftVector * 300.0,"Magnitud de LeftVector")
        PropPos:=LocationFRUToLUF(TheRock.GetTransform().Translation)
        NewPos:=PropPos + LeftVector * 300.0

        # TheRock.Teleport(NewPos,rotation{})
        # #

        # #
        # ForwardToLeftRot:rotation = MakeRotationFromEulerDegrees(0.0, 90.0, 0.0)
        # UpToForward:rotation = MakeRotationFromEulerDegrees(90.0, 0.0, 0.0)
        
        # UpToLeft:rotation = UpToForward * ForwardToLeftRot	
        # DebugRotation(ForwardToLeftRot,"ForwardToLeftRot")
        # DebugRotation(UpToForward,"UpToForward aqui rota eje X y en teoria es el roll osea inclinar la cabeza a la derecha")
        # DebugRotation(UpToLeft,"Este es el resultado de multiplicar ambas rotaciones")

        # Print("Teletransportandolo en ForwardToLeft es decir 90 grados hacia la izquierda", ?Duration:=4.0)
        # TheRock.Teleport(NewPos,ForwardToLeftRot)
        # Sleep(4.0)
    
        # Print("Volvemos a la posicion original xd", ?Duration:=4.0)
        # TheRock.Teleport(NewPos,OriginalRot)
        # Sleep(4.0)

        # Print("Teletransportandolo en UpToForward, este es el roll en donde se inclina hacia la izquierda", ?Duration:=4.0)
        # TheRock.Teleport(NewPos,UpToForward)
        # Sleep(4.0)

        # Print("Volvemos a la posicion original xd", ?Duration:=4.0)
        # TheRock.Teleport(NewPos,OriginalRot)
        # Sleep(4.0)

        # Print("Hacemos la multiplicacion de ambas rotaciones", ?Duration:=4.0)
        # TheRock.Teleport(NewPos,UpToLeft)

        #
        UpVector:vector3=vector3{Up:=1.0}
        UpToForwardR:rotation = MakeRotationFromEulerDegrees(90.0, 0.0, 0.0)
        forwardVector:=UpVector*UpToForwardR
        NewPos2:=PropPos + (forwardVector * 300.0)
        TheRock.Teleport(NewPos2,rotation{})


    # Genera una posición sobre el círculo dado el centro, radio y ángulo (grados)
    GetPointOnCircle(Center:SpatialMath.vector3, Radius:float, AngleDegrees:float):SpatialMath.vector3 =
        AngRad := SpatialMath.DegreesToRadians(AngleDegrees)
        SpatialMath.vector3{
            X := Center.X + Radius * Cos(AngRad),
            Y := Center.Y + Radius * Sin(AngRad),
            Z := Center.Z
        }

    # Hace que un Guard patrulle (camine por puntos) alrededor del Location en el Radio dado
    PatrolCircle(Guard:agent, Center:SpatialMath.vector3, Radius:float, ?Points:int:=8, ?PauseTime:float:=1.0)<suspends>:void =
        if:
            FortChar := Guard.GetFortCharacter[]
            Nav := FortChar.GetNavigatable[]
        then:
            loop:
                # Opcional: el Guard recorrerá el círculo indefinidamente
                for (Step := 0..Points-1):
                    Angle := (360.0 / (Points*1.0)) * Step
                    TargetPos := GetPointOnCircle(Center, Radius, Angle)
                    Result := Nav.NavigateTo(MakeNavigationTarget(TargetPos))
                    # Esperar que complete el movimiento
                    case (Result):
                        navigation_result.Reached =>
                            Print("Guard llegó al punto en el círculo")
                        navigation_result.Interrupted =>
                            Print("Movimiento interrumpido ")
                        navigation_result.Blocked =>
                            Print("Movimiento Bloqueado ")
                        _=>
                    Sleep(PauseTime) # Hace una pausa en cada punto