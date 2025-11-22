using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Simulation }
using {player_module.ui_module}
using { /Fortnite.com/UI }
using {/Verse.org/Assets}
using { /Verse.org/Colors/NamedColors }

#0 Time
#1 Targets

MakeScenarioInfo<constructor>(Name:string,Mode:int,Goal:int):=scenario_inf:
    Name:=Name
    Mode:=Mode
    Goal:=Goal

routine_info:=class():
    var Name:string=""
    var HasModeTarget:logic=false
    #Si hay un scenario con mode Targets esto se vuelve false si son puros Time daremos la Duracion aproximada
    #Si hay scenario con mode Targets sumaremos el tiempo que tarde en hacer cada uno de los scenarios con Targets + los tiempos de los demas xd

    #Podemos dejarlo como opcional si todos los scenarios son MOde Time para indicarle el tiempo mas o menos que se tardara en completar la rutina
    #No es necesario guardar los que tienen mode Targets porque al pasar al siguiente escenario de la rutina podemos guardar ese tiempo en una variable general que indica el tiempo
    #que lleva la rutina y se le suma el tiempo que tarde en completar todos los targets
    var Duration:?int=false  
    var Scenarios:[]scenario_inf = array{}

scenario_inf:=class():
    Name:string=""
    Mode:int=0
    Goal:int=0


routine_manager:=class():

    var Routines:[]routine_info=array{}
    #Nos ayuda para trabajar en el actual routine que estemos ya sea creando o modificando un existente
    var IndexRoutine:int=0
    #Para manejar cuantos scenarios hay actualmente en la rutina que se esta trabajandno
    var ScenarioSize:int=0
    var CurrentPage:int=0

    var CurrentScenario:string=""
    var CurrentMode:int=0 # 0 Time #1 Targets
    var CurrentGoal:int=0 #Cuando se selecciona un scenario dentro de la lista lo guardamos en el current por si lo quiere guardar y deshabilitar ese boton ya que es la seleccion actual

    var TimeGoal:[]string=array{"1:00","2:00","3:00"}

    #Si le da a la opcion de Aplicar a todo podemos mostrarle a los que no se les aplicara que puede ser FreeBuild y mapas de Piece Control para que lo personalice a mas tiempo
    #Pero tambien que le aparezca la opcion de rellenarlo o que le aplique a el tambien

    Init():void=
        
        SaveButton:=MakeButton("Quiet","Guardar")
        SaveButton.OnClick().Subscribe(SaveScenario)
        CancelButton:=MakeButton("Quiet","X")
        CancelButton.OnClick().Subscribe(CancelScenarioSelected)

        GoalButtons:=for(I:=0..2,Goal:=TimeGoal[I]):
            B:=MakeButton("Quiet",Goal)
            B.OnClick().Subscribe(GetGoal)
            B

    UpdateScenarioSelected(Scenario:string):void=set CurrentScenario = Scenario

    ShowSettingsScenario(Wdata:widget_message):void={}
        #Mostramos el Settings xd
        #Actualizamos el nombre
        #Indicamos el boton

    GetGoal(Wdata:widget_message):void=
        TextGoal:=Wdata.Source.CastButton().GetText()
        if(CurrentMode = 0): #Time
            CastGoal:=for(I:=0..1,T:=TextGoal[I], T <> ":") do T #Solo seria 2 digitos como maximo puede ser 1:00 o 10:00 para arriba
            set CurrentGoal = InitConvert(CastGoal)
        else: #1 Targets
            set CurrentGoal = InitConvert(TextGoal) #Sera de 1 a 100 o mas de 100?

    SaveScenario(Wdata:widget_message):void=
        NewScenario:=MakeScenarioInfo(CurrentScenario, CurrentMode, CurrentGoal)
        if(set Routines[IndexRoutine].Scenarios +=array{NewScenario}):

            if:
                CurrentMode = 0,Routines[IndexRoutine].HasModeTarget = false
                set Routines[IndexRoutine].Duration = option{GetNewRoutineTime()}

            else if:
                Routines[IndexRoutine].HasModeTarget = false
                set Routines[IndexRoutine].HasModeTarget = true

    GetNewRoutineTime()<transacts>:int=
        if(SourceTime:=Routines[IndexRoutine].Duration?):
            SourceTime + CurrentGoal
        else:
            CurrentGoal

    CancelScenarioSelected(Wdata:widget_message):void=
        Print("Cancelando xd", ?Duration:=6.0)
        #Dejamos de mostrar el cuadro para configurar y guardar el nuevo scenario dejando visible los scenarios actuales

    
    #Recivimos el nombre del Scenario y que categoria pertenece para luego poder dar la opcion de aplicar todo por categorias
    emojis:[]string=array{"🤍","❤️","❌","✅","X","✏️"}
    # Text<localizes>(InText : string) : message = "{InText}"
   

    InitConvert(input:string):int= 
        digitMap :=map {
            "0"=> 0,
            "1"=> 1,
            "2"=> 2,
            "3"=> 3,
            "4"=> 4,
            "5"=> 5,
            "6"=> 6,
            "7"=> 7,
            "8"=> 8,
            "9"=> 9
        }
        var resultconverted:int =0
        length:=input.Length

        for:
            i:=0..length-1
            digitChar:=ToString(input[i])
            digitValue:=digitMap[digitChar]
        do:
            exponent:=(length-i-1)*1.0
            Print("The exponent is {exponent}", ?Duration:=6.0)
            positionValue:=Pow(10.0,exponent)
            if(set resultconverted += Int[digitValue*positionValue],Imp:=Int[digitValue*positionValue]):
                Print("El primer que se ira sumando es {Imp}", ?Duration:=6.0)


        Print("El resultado final es {resultconverted}", ?Duration:=6.0)
        resultconverted

    InitTest(Agent:agent):void=
        Buttons:=for(emoji:emojis):
            MakeButton("Quiet",emoji)

        Buttons2:=for(emoji:emojis) do text_block{DefaultText:=Text(emoji)}
        Slots:=MakeSlotsSameMargin(MakeStackBoxSlot,Buttons+Buttons2,horizontal_alignment.Center,vertical_alignment.Center,margin{Bottom:=35.0})
        StackBox:stack_box=stack_box{Orientation:=orientation.Vertical,Slots:=Slots}

        Agent.AddStackBox(StackBox)

