using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Simulation }
using { /Fortnite.com/Devices }
using { /Verse.org/Random }
using { /Verse.org/Simulation/Tags }


target_manager:=class<concrete>():
    @editable Name:string=""
    @editable Category:string=""
    @editable MinimumPosition:vector3=vector3{X:=-8448.000000,Y:=-768.000000,Z:=512.000000}
    @editable MaximumPosition:vector3=vector3{X:=-7808.0,Y:=-769.0,Z:=0.0}
    @editable Scale:vector3=vector3{}
    UpdateScenario(Obj:target_manager,Targets:[]creative_prop):void=
        Print("Done", ?Duration:=6.0)
        for(Target:Targets):
            TransformProp:transform=transform:
                Scale:=Scale
                Translation:=Target.GetTransform().Translation #Hacer un codigo para que de la posicion sea random y no sea repetitivo al inicio jijijii
            if(Target.TeleportTo[TransformProp]):
                Print("Updated", ?Duration:=6.0)
        
    
flickshoot:=class<concrete>(target_manager):
    #Falta ver que las targets no esten pegadas 
    Category<override>:string="FlickShoot"
    PlayGame(TargetDamaged:creative_prop):void=
        RanX := GetRandomFloat(MinimumPosition.X, MaximumPosition.X)
        RanY := GetRandomFloat(MinimumPosition.Y, MaximumPosition.Y)
        RanZ := GetRandomFloat(MinimumPosition.Z, MaximumPosition.Z)
        NewPosition :=vector3 {X:= RanX, Y:=RanY, Z:=RanZ}
        TransformProp:transform=transform:
            Scale:=Scale
            Translation:=NewPosition
        #if(IsPositionValid[NewPosition]):
        if:
            TargetDamaged.TeleportTo[TransformProp]
        then:
            Print("You hit a target from game {Name}", ?Duration:=6.0)
        
    # IsPositionValid(NewPosition:vector3)<transacts><decides>:void=
    #     for(Target:Targets):
    #         Position:=Target.GetTransform().Translation
    #         if(ToString(NewPosition) = ToString(Position)):
    #             false?
        
tracking:=class<concrete>(target_manager):
    Category<override>:string="Tracking"



