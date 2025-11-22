
using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/Assets }
using { /Fortnite.com/Characters }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { player_module.debug_draw_module }

pet:=class():
    Name:string="Pedrito"
    DisplayName(Pet:pet,name:string):void=
        Print("The name is {name}", ?Duration:=6.0)
Cat:=class(pet):
    Meow():void=DisplayName(Self,Name)
    # DisplayName(Pet:pet,name:string):void=
    #     Print("The name is {name}", ?Duration:=6.0)

#target := class(tag){} #Si tira error se esta usando en otro lado este nombre xd
Collidables:=class(tag){}




CollisionEventParams := class:  #For Passing / Disposing Spawned Prop Used For Casting
    _Prop1 : creative_prop

target_behavior:=class:
    var Targets:[]creative_prop=array{}
    # InitTags():void=
    #     TaggedTargets := GetCreativeObjectsWithTag(target{})
    #     for (TaggedActor : TaggedTargets, Target := creative_prop[TaggedActor]):
    #         set Targets +=array{Target}

MakeTargets<constructor>(targets:[]creative_prop):=target_behavior:
    Targets:=targets


SmallTest := class(creative_device):
    ItemRemover:item_remover_device=item_remover_device{}

    var CurrentObj:Cat=Cat{}
    OnBegin<override>()<suspends>:void=
        # Print("INIT OUR TEST FOR OUR AIM TRAINER", ?Duration:=6.0)
        # CurrentObj.Meow()
        # Sleep(3.0)
        # Print("Creating a new instance", ?Duration:=6.0)
        # NewObj:Cat=Cat{Name:="Jose Luis"}
        # set CurrentObj = NewObj
        # CurrentObj.Meow()
        # Collidable_Objects := GetCreativeObjectsWithTag(Collidables{})
        # for(Item : Collidable_Objects):
        #     if(Prop := creative_prop[Item]):
        #         if(Prop.IsValid[]):
        #             set _Collidables += array{Prop}

        OrbCaster.PressedEvent.Subscribe(StageFortCharacter)    #Gets Fort Char From Agent and starts Casting Orb for that player
      
        # spawn{AwaitCollisionEvent()}    #Loop that awaits and handles collision events
    
        
    CollisionEvent : event(CollisionEventParams) = event(CollisionEventParams){}    #Signaled when collision is detected and passes prop for disposal

    @editable CastObject : creative_prop_asset = DefaultCreativePropAsset   #Must Match the prop that has the collidable tag in terms of default Length, Width, and Height

    #TouchingMat : material = Mat0.MI_Touching   #Only for visualization
    #NotTouchingMat : material = Mat0.MI_Not_Touching    #Only for visualization

    var _Collidables :[]creative_prop = array{} #For Storing Valid Props With Tags

    @editable OrbCaster : input_trigger_device = input_trigger_device{}
    @editable Position:input_trigger_device=input_trigger_device{}

    
    StageFortCharacter(Agent:agent):void=
        if(Character:=Agent.GetFortCharacter[]):
            spawn:
                CastOrb(Character)

    

    CollisionLoop(Orb:creative_prop)<suspends>:void=
        loop:   #This could be optimized. Could Maybe Grab the closest X amount of props before checking collision instead of all but this is fine for testing
            Sleep(0.05)
            for(Prop:_Collidables):
                if(Orb.IsValid[]):
                    if(Prop.IsValid[]):
                        HasCollided := IsColliding(Orb, Prop)
                        if(HasCollided = true):
                            Sleep(5.0)
                            break

    GetRadius(Prop:creative_prop):float= 
        if(Prop.IsValid[]):
            DefaultRadius := 100.0  #if you're not using blenders default UV Sphere you must know your mesh's default radius in cm and update this value here
            _Scale := Prop.GetTransform().Scale
            AvgScale := (_Scale.X + _Scale.Y + _Scale.Z) / 3.0  #Scale Must Be Uniform on all axes
            Radius := DefaultRadius * AvgScale  #Scale Will Alter the overall radius
            return Radius
        return 100.0

    AwaitCollisionEvent()<suspends>:void=
        loop:
            Task := CollisionEvent.Await()
            Print("Signal Recieved")
            Prop := Task._Prop1
            if(Prop.IsValid[]):
                Prop.Dispose()

    IsColliding(Sphere_A:creative_prop, Sphere_B:creative_prop):logic=
        Prop1Radius := GetRadius(Sphere_A)
        Prop2Radius := GetRadius(Sphere_B)
        if(Sphere_A.IsValid[] and Sphere_B.IsValid[]):
            Dist := Distance(Sphere_A.GetTransform().Translation, Sphere_B.GetTransform().Translation)
            if( Dist < (Prop1Radius + Prop2Radius) ):
                #Print("Objects Colliding")
                #Sphere_A.SetMaterial(TouchingMat)  #Only for visualization
                #Sphere_B.SetMaterial(TouchingMat)  #Only for visualization
                CollisionEvent.Signal(CollisionEventParams{_Prop1 := Sphere_A}) # Passes the spawned orb that collided for disposal
                return true
            #Print("Objects Do Not Collide")
            #Sphere_A.SetMaterial(NotTouchingMat)   #Only for visualization
            #Sphere_B.SetMaterial(NotTouchingMat)   #Only for visualization
        else:
            Print("Not Valid")
        return false

    CastOrb(Character:fort_character)<suspends>:void=
        var DistanceTraveled : float = 0.0
        InitialLocation := Character.GetTransform().Translation  #init loc for spawning orb to cast
        InitialRotation := Character.GetViewRotation()
        YPR := InitialRotation.GetYawPitchRollDegrees()
        if(Pitch := YPR[1]):    #Get Pitch For Future Offset / Calculating a new Z height when casting
            if:
                Prop := SpawnProp(CastObject, InitialLocation, IdentityRotation())(0)?
                Prop.IsValid[]
                Prop.TeleportTo[InitialLocation, InitialRotation]   #Prob don't need this
            then:
                if(Prop.IsValid[]):
                    spawn:
                        CollisionLoop(Prop) #Check Collision for this this spawned orb
                loop:
                    if(DistanceTraveled >= 14000.0):    #max distance orb can travel before being disposed. 
                        break
                    Sleep(0.01)
                    if(Prop.IsValid[]):
                        LocalForwardDirection := Prop.GetTransform().Rotation.GetLocalForward() #0 - 1 range
                        NormalizedLocalForward := Normalize(LocalForwardDirection) # -1 to 1 range  | Normalize Function & Magnitude Function can be found in "Utils"
                        TravelDist := 2400.0 #cm to increment the orb by | Play with distance and MoveTo Speed to fit your use case
                        X_Offset := NormalizedLocalForward.X * TravelDist   # gets the normalized new directions to be a sizable number for offsetting the last translation
                        Y_Offset := NormalizedLocalForward.Y * TravelDist
                        Z_Offset := NormalizedLocalForward.Z * TravelDist
                        TargetLocation := vector3{X := Prop.GetTransform().Translation.X + X_Offset, Y := Prop.GetTransform().Translation.Y + Y_Offset, Z := Prop.GetTransform().Translation.Z + Z_Offset}  #Add Offsets For Casting Forward
                        if(Prop.IsValid[]):
                            Prop.MoveTo(TargetLocation, Prop.GetTransform().Rotation, 0.5)

                            set DistanceTraveled += TravelDist
                        else:
                            break
                    else:
                        break
                if(Prop.IsValid[]):
                    Prop.Dispose()


       