using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }
using { /Fortnite.com/UI }

using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Fortnite.com/Devices }
using { /Verse.org/Colors/NamedColors }
using { /Verse.org/Random }
using { /Fortnite.com/AI }

player_module<public>:=module:
    ui_module<public>:=module:
        using { /UnrealEngine.com/Temporary/SpatialMath }  #DEJAMOS ESTE PORQUE VERSE.ORG/SPATIALMATH AUN NO TIENE SOPORTE PARA VECTOR2 (UI_MODULE)

        Text<public><localizes>(InText : string) : message = "{InText}"

        (Wdata:widget_message).RemoveOverlay<public>(OverlayIn:overlay):void=
            if(Player:=player[Wdata.Player],PlayerUI:=GetPlayerUI[Player]){PlayerUI.RemoveWidget(OverlayIn)}

        (Agent:agent).AddOverlayInputs<public>(Overlay:overlay):void=
            if:
                Player:=player[Agent]
                PlayerUI:=GetPlayerUI[Player]
            then:
                PlayerUI.AddWidget(Overlay,player_ui_slot{InputMode:=ui_input_mode.All})

        (Agent:agent).AddStackBox<public>(Overlay:stack_box):void=
            if:
                Player:=player[Agent]
                PlayerUI:=GetPlayerUI[Player]
            then:
                PlayerUI.AddWidget(Overlay,player_ui_slot{InputMode:=ui_input_mode.All})

        (Player:player).AddOverlay<public>(Overlay:overlay):void=
            if:
                PlayerUI:=GetPlayerUI[Player]
            then:
                PlayerUI.AddWidget(Overlay,player_ui_slot{InputMode:=ui_input_mode.None})

        (Player:player).RemoveOverlay<public>(Overlay:overlay):void=
            if:
                PlayerUI:=GetPlayerUI[Player]
            then:
                PlayerUI.RemoveWidget(Overlay)

    
        (Widget:widget).CastButton<public>()<transacts>:text_button_base=
            var B:text_button_base=button_loud{}
            if(Button:=text_button_base[Widget]) then set B =Button
            B

        (Widget:widget).CastTextBlock<public>()<transacts>:text_block=
            var TxtBlck:text_block=text_block{}
            if(TextBlock:=text_block[Widget]) then set TxtBlck=TextBlock
            TxtBlck
            
        (TextB:string).GetKey<public>(Map:[string]string):string=
            for(Language->Value:Map):
                if(TextB=Value):
                    return Language
            return ""

        HideWidget<public>(W:widget):void=
            W.SetVisibility(widget_visibility.Collapsed)

        ShowWidget<public>(W:widget):void=
            W.SetVisibility(widget_visibility.Visible)

        (State:widget_visibility).IsHide<public>()<transacts><decides>:void=
            State = widget_visibility.Collapsed
                
        (State:widget_visibility).IsVisible<public>()<transacts><decides>:void=
            State = widget_visibility.Visible

        DebugVisibility<public>(State:widget_visibility):void=
            if(State = widget_visibility.Visible):
                Print("La visibilidad del widget a evaluar es VISIBLE", ?Duration:=6.0)
            else if(State = widget_visibility.Hidden):
                Print("La visibilidad del widget a evaluar es HIDDEN", ?Duration:=6.0)
            else if(State =widget_visibility.Collapsed):
                Print("La visibilidad del widget a evaluar es COLLAPSED", ?Duration:=6.0)
            
        OverlaySlotsVisibility<public>(OS:[]overlay_slot,State:widget_visibility):void=
            for(slot:OS):
                slot.Widget.SetVisibility(State)

        StackBoxSlotsVisibility<public>(OS:[]stack_box_slot,State:widget_visibility):void=
            for(slot:OS):
                slot.Widget.SetVisibility(State)
        
        HideOSlot<public>(OS:overlay_slot):void=
            OS.Widget.SetVisibility(widget_visibility.Collapsed)

        ShowOSlot<public>(OS:overlay_slot):void=
            OS.Widget.SetVisibility(widget_visibility.Visible)

        HideSBSlot<public>(SBS:stack_box_slot):void=
            SBS.Widget.SetVisibility(widget_visibility.Collapsed)

        ShowSBSlot<public>(SBS:stack_box_slot):void=
            SBS.Widget.SetVisibility(widget_visibility.Visible)

        # Advance xd #
        # MakeArray<public>(MakeWidget(:e):w, E:[]e where e:type,w:type):[]w=
        #     for(Welement:E):
        #         MakeWidget(Welement)

        # MakeArray<public>(MakeWidget(:tuple(n,e)):w, N:n,E:[]e where e:type,w:type,n:type):[]w=
        #     for(Welement:E):
        #         MakeWidget(N,Welement)

        MakeSlotsSameMargin<public>(MakeWidget(:tuple(w,h,v,m)):slt, W:[]w ,Hzntal:h,Vtcal:v,Mrgin:m where slt:type,w:type,h:type,v:type,m:type):[]slt=
            #Es mas para StackBoxs
            for(Wdget:W):
                MakeWidget(Wdget,Hzntal,Vtcal,Mrgin)

        MakeSlots<public>(MakeWidget(:tuple(w,h,v,m)):slt, W:[]w ,Hzntal:h,Vtcal:v,Mrgin:[]m where slt:type,w:type,h:type,v:type,m:type):[]slt=
            #Es mas para StackBoxs
            for:
                I:=0..W.Length
                Wdget:=W[I]
                Margin:=Mrgin[I]
            do:
                MakeWidget(Wdget,Hzntal,Vtcal,Margin)
           
        #Version no terminada
        # MakeSlots<public>(MakeWidget(:tuple(w,h,v,p)):slt,Margin(:tuple(h,v,m)):p, W:[]w ,Hzntal:h,Vtcal:v,Mrgins:[]m where slt:type,w:type,h:type,v:type,m:type,p:type):[]slt=
        #     #Los dos arrays tienen que tener el mismo tamaño
        #     var It:int=0
        #     var Slots:[]slt=array{}
        #     for(Wdget:W):
        #         if(Mrgin:=Mrgins[It]):
        #             Normalized:=Margin(Hzntal,Vtcal,Mrgin)
        #             set Slots +=array{MakeWidget(Wdget,Hzntal,Vtcal,Normalized)}
        #     Slots

        MakeButton<public>(ButtonName:string,TextButton:string):text_button_base=
            var B:text_button_base=button_loud{}
            Buttons:=map{"Quiet"=>button_quiet{DefaultText:=Text(TextButton)},"Loud"=>button_loud{DefaultText:=Text(TextButton)},"Regular"=>button_regular{DefaultText:=Text(TextButton)}}
            if(Button:=Buttons[ButtonName]):
                set B =Button
           B
            
        (TextToChange:text_block).HandleRemoveWidget<public>()<suspends>:void=
            OldText:=TextToChange.GetText()
            Texts:[]string=array{"1","2","3","4,","5"}
            MaxValue:=Texts.Length-1
            loop:
                Index:=GetRandomInt(0,MaxValue)
                if:
                    NewText:=Texts[Index]
                    OldText<>NewText
                then:
                    TextToChange.SetText(Text("{NewText}"))
                    break

        MakeOverlaySlot<public>(Widget:widget,Horizontal:horizontal_alignment,Vertical:vertical_alignment,Padding:margin):overlay_slot= 
            overlay_slot:
                Widget:=Widget
                HorizontalAlignment:= Horizontal
                VerticalAlignment:=Vertical
                Padding:=Padding

        MakeStackBoxSlot<public>(Widget:widget,Horizontal:horizontal_alignment,Vertical:vertical_alignment,Padding:margin):stack_box_slot=
            stack_box_slot:
                Widget:=Widget
                HorizontalAlignment:= Horizontal
                VerticalAlignment:=Vertical
                Padding:=Padding
 
        NormalizeMargin<public>(HorizontalAlignment:horizontal_alignment,VerticalAlignment:vertical_alignment,FirstSecondValue:vector2):margin= #Listo pero no probado
            #First Value = HorizontaAlignment , Second Value = VerticalAlignment
            Horizontal:=map{horizontal_alignment.Center=>1,horizontal_alignment.Left=>1,horizontal_alignment.Right=>2}
            Vertical:=map{vertical_alignment.Center=>1,vertical_alignment.Top=>1,vertical_alignment.Bottom=>2}
            var CastMargin:margin=margin{}
            if(HzontalMargin:=Horizontal[HorizontalAlignment],VticalMargin:=Vertical[VerticalAlignment]):
                Margin:=margin:
                    Left:=if(HzontalMargin=1) then FirstSecondValue.X else 0.0
                    Top:=if(VticalMargin=1) then FirstSecondValue.Y else 0.0
                    Right:=if(HzontalMargin=2) then FirstSecondValue.X else 0.0
                    Bottom:=if(VticalMargin =2) then FirstSecondValue.Y else 0.0
                set CastMargin = Margin
            CastMargin
            
        overlay_slot_info<public>:=class<concrete>():
            @editable HorizontalAlignment:horizontal_alignment=horizontal_alignment.Left
            @editable VerticalAlignment:vertical_alignment=vertical_alignment.Top
            @editable Margin:[]vector2=array{}


    debug_draw_module<public>:=module:

        using { /Verse.org/Colors }
        using { /UnrealEngine.com/Temporary/SpatialMath }
        
        my_debug_draw<public> := class(debug_draw_channel) {}

        MakeDebugBox<public>(MaxPos:vector3,MinPos:vector3,Color:color,ClearBoxEvent:event())<suspends>:void=
            DebugDraw:debug_draw = debug_draw{Channel := my_debug_draw}
            #Vertices
            v1 := vector3{X:=MinPos.X, Y:=MinPos.Y, Z:=MinPos.Z}
            v2 := vector3{X:=MaxPos.X, Y:=MinPos.Y, Z:=MinPos.Z}
            v3 := vector3{X:=MinPos.X, Y:=MaxPos.Y, Z:=MinPos.Z}
            v4 := vector3{X:=MaxPos.X, Y:=MaxPos.Y, Z:=MinPos.Z}
            v5 := vector3{X:=MinPos.X, Y:=MinPos.Y, Z:=MaxPos.Z}
            v6 := vector3{X:=MaxPos.X, Y:=MinPos.Y, Z:=MaxPos.Z}
            v7 := vector3{X:=MinPos.X, Y:=MaxPos.Y, Z:=MaxPos.Z}
            v8 := vector3{X:=MaxPos.X, Y:=MaxPos.Y, Z:=MaxPos.Z}

            DebugDraw.DrawLine(v1, v2, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v2, v4, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v4, v3, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v3, v1, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v5, v6, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v6, v8, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v8, v7, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v7, v5, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v1, v5, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v2, v6, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v3, v7, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            DebugDraw.DrawLine(v4, v8, ?Color:=Color, ?Thickness:=1.0,?Duration:=20.0)
            ClearBoxEvent.Await()
            DebugDraw.ClearChannel()

    # #Para pulir el aim trainer
    # (Target:creative_prop).GF<public>():vector3=
    #     return Target.GetTransform().Rotation.GetLocalForward()*700.0

    spatial_module<public>:=module:
        using { /Verse.org/SpatialMath }
        using { /UnrealEngine.com/Temporary }

        DebugLocation<public>(Location:vector3,extra:string):void=
            # FRUString:=SpatialMath.ToString(LocationLUFToFRU(Location))
            Print("Debugging Location", ?Duration:=6.0)
            if(extra<>"") then Print("{extra}", ?Duration:=6.0)
            Print("LUF: {Location}", ?Duration:=6.0)
            Print("FRU: {SpatialMath.ToString(LocationLUFToFRU(Location))}", ?Duration:=6.0)

        DebugRotationFRU<public>(Rotation:SpatialMath.rotation,extra:string):void=
            Print("Debugging Rotation", ?Duration:=6.0)
            if(extra<>"") then Print("{extra}", ?Duration:=6.0)
            Print("LUF: {RotationFRUToLUF(Rotation)}", ?Duration:=6.0)
            Print("FRU: {SpatialMath.ToString((Rotation))}", ?Duration:=6.0)

        DebugRotationLUF<public>(Rotation:rotation,extra:string):void=
            Print("Debugging Rotation", ?Duration:=6.0)
            if(extra<>"") then Print("{extra}", ?Duration:=6.0)
            Print("LUF: {Rotation}", ?Duration:=6.0)
            Print("FRU: {SpatialMath.ToString(RotationLUFToFRU(Rotation))}", ?Duration:=6.0)


        (Prop:creative_prop).Teleport<public>(Location:vector3,Rotation:rotation):void=
            if(Prop.TeleportTo[LocationLUFToFRU(Location),RotationLUFToFRU(Rotation)]):
                Print("Prop has been teleported successfully", ?Duration:=6.0)

        LocationFRUToLUF<public>(LocationFRU:SpatialMath.vector3)<transacts>:vector3=
            SpatialMath.FromVector3(LocationFRU) #return Location converted into LUF
            
        LocationLUFToFRU<public>(Location:vector3)<transacts>:SpatialMath.vector3=
            SpatialMath.FromVector3(Location) #return Location converted into FRU

        RotationFRUToLUF<public>(RotationFRU:SpatialMath.rotation)<transacts>:rotation=
            SpatialMath.FromRotation(RotationFRU) #return rotation converted into LUF

        RotationLUFToFRU<public>(Rotation:rotation)<transacts>:SpatialMath.rotation=
            SpatialMath.FromRotation(Rotation) #return rotation converted into FRU

        TransformFRUToLUF<public>(TransformFRU:SpatialMath.transform)<transacts>:transform=
            SpatialMath.FromTransform(TransformFRU) #reutrn transform converted into LUF

        TransformLUFToFRU<public>(Transform:transform)<transacts>:SpatialMath.transform=
            SpatialMath.FromTransform(Transform) #return transform converted into FRU
            
        
    