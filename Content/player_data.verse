using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }

#Mapas Favoritos
#Rutinas

player_data := class<final><persistable>:
    Version:int=0
    Language:string=""
    MyFavoriteScenarios:favorite_scenarios=favorite_scenarios{}

MakePlayerData<constructor>(OldData:player_data)<transacts>:=player_data:
    Version:=OldData.Version
    Language:=OldData.Language
    MyFavoriteScenarios:=OldData.MyFavoriteScenarios


var PlayerDataMap:weak_map(player, player_data) = map{}