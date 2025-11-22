using { /Verse.org/Simulation }
using {player_module.ui_module}
player_service:=class():
    LanguageUI:language_ui=language_ui{}
    PlayerReadyEvent<public>:event(string)=event(string){}

    ValidPlayerLanguage(Player:player):void=
        if:
            PlayerData:=PlayerDataMap[Player]
        then:
            MyLanguage:=PlayerData.Language
            if(IsLanguageSelected(MyLanguage)?):
                PlayerReadyEvent.Signal(MyLanguage)
            else:
                SelectLanguage(Player)
                spawn{AwaitLanguageChoice(Player)}

    AwaitLanguageChoice(Player:player)<suspends>:void=
        LanguageSelected:=LanguageUI.LanguageSavedEvent.Await()
        PlayerReadyEvent.Signal(LanguageSelected)
        Player.RemoveOverlay(LanguageUI.Overlay)
        
    IsLanguageSelected(Language:string)<transacts>:logic=
        if(Language<>""):
                return true
        else:
            return false
        
    SelectLanguage(Player:player):void=
        if:
            Agent:=agent[Player]
        then:
            Agent.AddOverlayInputs(LanguageUI.MakeOverlay())