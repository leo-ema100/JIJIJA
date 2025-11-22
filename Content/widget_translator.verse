using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }
using {player_module.ui_module}
using { /Fortnite.com/UI }
using {/Verse.org/Assets}
using { /Verse.org/Colors/NamedColors }

sub_callback:=type{_(:text_button_base):void}

scenario_panel:=struct:
    Favorite:widget=button_loud{}
    Routine:widget=button_loud{}
    Play:widget=button_loud{}
    Time:widget=text_block{} 
    Targets:widget=text_block{}  
    TimeGoals:[]widget=array{}#GoalScenario 1:00 2:00 3:00
    TargetsGoals:[]widget=array{}#GoalScenario 20, 40, 60

widgets_ui:=struct:
    ScenarioPanel:scenario_panel=scenario_panel{}
    PageButtons:[]text_button_base =array{} #[0] Next Page [1] Previous Page
   
widgets_translate:=struct:
    Navigation:[string]widget=map{}
    ScenarioPanel:[string]widget=map{}

#Esta clase le coloca texto a los widgets y los actualizara una vez el idioma ha sido cambiado

#Esta clase puede ser utilizada unicamente para todas las personas (maximo pensado para 3-4) incializarla en GameManager, Si iniciamos los widgets en MainUIManager
widget_translator:=class(player_library):
    # Text<localizes>(InText : string) : message = "{InText}"
    var Language:string =""
    var WidgetsToTranslate:widgets_translate=widgets_translate{}
  
    ChangeLanguage(NewLanguage:string):void=
        Print("Changing the Language", ?Duration:=6.0) 
        set Language = NewLanguage

            TranslatedUIElements(GetNavigatonMaps(),WidgetsToTranslate.Navigation)
            TranslatedUIElements(GetScenarioPanelMaps(),WidgetsToTranslate.ScenarioPanel)
       
    TranslatedUIElements(Maps:[string][string]string,Widgets:[string]widget):void=    
        for:
            Key->Widget:Widgets
            Map:=Maps[Key]
            Translated:=Map[Language]
        do:
            if(Button:=text_button_base[Widget])then Button.SetText(Text("{Translated}"))
            else if(TextBlock:=text_block[Widget])then TextBlock.SetText(Text("{Translated}"))

    GetSPTranslated(Button:string):string= #Scenario Panel
        Print("Traduccion que se necesita {Button}", ?Duration:=6.0)
        if(Button ="Play",PlayTranslated:=PlayMap[Language]):
            PlayTranslated
        else if(Button="Favorite",FavoriteTranslated:=FavoriteMap[Language]):
            FavoriteTranslated
        else if(Button="FreeTime",FreeTimeTranslated:=FreeTimeMap[Language]):
            FreeTimeTranslated
        else if(Button="Time",TimeTranslated:=TimeMap[Language]):
            TimeTranslated
        else if(Button="Targets",TargetsTranslated:=TargetsMap[Language]):
            TargetsTranslated
        else:
            Print("No se encontro traduccion para eso en Scenario Panel", ?Duration:=6.0)
            ""

    GetNavTranslated(Button:string):string=
        Print("Traduccion que se necesita {Button}", ?Duration:=6.0)
        if(Button ="Favorites",FavoritesTranslated:=FavoritesMap[Language]):
            FavoritesTranslated
        else if(Button="RoutineNav",RoutineTranslated:=RoutineNavMap[Language]):
            RoutineTranslated
        else if(Button="Configuration",SettingsTranslated:=SettingsMap[Language]):
            SettingsTranslated
        else if(Button="Back",BackTranslated:=BackMap[Language]):
            BackTranslated
        else:
            Print("No se encontro la traduccion para eso papa en Navigation", ?Duration:=6.0)
            ""
        

 