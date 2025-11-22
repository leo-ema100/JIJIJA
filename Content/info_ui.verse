using { /UnrealEngine.com/Temporary/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Simulation }

info_settings_ui:=class<concrete>():
    @editable Input:string="Keyboard"
    @editable Navigation:info_margins=info_margins{}
    @editable SBScenarios:info_margins=info_margins{}
    @editable Languages:language_margin=language_margin{}
    @editable LanguageTitle:margins=margins{}
    @editable Description:margins=margins{}

info_keyboard:=class<concrete>(info_settings_ui):
    Input<override>:string="Keyboard"
    

# info_controller:=class<concrete>(info_settings_ui):
#     Input<override>:string="Controller"
#     @editable Navigation1:info_margins=info_margins{} #Close Settings, Minimap, Language
#     @editable Navigation2:info_margins=info_margins{} #

info_margins:=class<concrete>():#StackBox
    @editable HorizontalAlignment:horizontal_alignment=horizontal_alignment.Center #Para el main container
    @editable VerticalAlignment:vertical_alignment=vertical_alignment.Center #Para el main container
    @editable Margin:margins=margins{} #Para el main container
    @editable SlotsMargins:?[]margins=false #Por si tienen distinto margin
    @editable SameSlotMargin:?margins=false #Por si es el mismo margin para todos los slots

margins:=struct<concrete>:
    @editable Left:float=0.0
    @editable Top:float=0.0
    @editable Right:float=0.0
    @editable Bottom:float=0.0

language_margin:=struct<concrete>:
    @editable Left:margins=margins{}
    @editable Center:margins=margins{}
    @editable Right:margins=margins{}
    @editable Slots:[]margins=array{}
  
info_leaderboard_ui:=class<concrete>():
    @editable Position:vector2=vector2{}
    @editable Size:vector2=vector2{}
