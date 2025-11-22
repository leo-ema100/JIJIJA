# # Límites de la cuadrícula 2x2
# LimitInf: []int = array{0, 1}  # Mitad inferior/izquierda
# LimitSup: []int = array{2, 3}  # Mitad superior/derecha

# # Funciones auxiliares simples y útiles (estas SÍ se usan)
# InLowerHalf(value:int):bool = LimitInf.Find[value] <> -1
# InUpperHalf(value:int):bool = LimitSup.Find[value] <> -1

# EvaluatePossibleZones(TargetGridPos:tuple(int,int), GuardGridPos:tuple(int,int))<suspends>:[]zone =
#     var PossibleZones:[]zone = array{}

#     # BodyBlock → bloquea todo
#     if (IsBodyBlock[]):
#         Print("BodyBlock detectado → zona actual se mantiene", ?Duration := 6.0)
#         set BodyBlockDetected = true
#         return array{}

#     # Si no hay jugador detectado, no hay zonas nuevas
#     if (not PlayerDetected?):
#         return array{}

#     Print("Evaluando zonas tácticas (jugador detectado)", ?Duration := 6.0)

#     let TX:int = TargetGridPos(0)
#     let GX:int = GuardGridPos(0)
#     let TY:int = TargetGridPos(1)
#     let GY:int = GuardGridPos(1)

#     # ==================== EJE X - IZQUIERDA / DERECHA ====================
#     # LeftHalf: jugador está a la izquierda (o misma mitad baja + altura válida)
#     if (
#         (InLowerHalf(TX) and InLowerHalf(GX) and isHeightValid[]) or
#         (InLowerHalf(TX) and GX = 2) or
#         (TX = 2 and InLowerHalf(GX)) or
#         (InUpperHalf(TX) and InUpperHalf(GX) and not isHeightValid[])
#     ):
#         Print("→ LEFT HALF", ?Duration := 6.0)
#         set PossibleZones += array{zone.LeftHalf}

#     # RightHalf: jugador está a la derecha
#     if (
#         (InUpperHalf(TX) and InUpperHalf(GX) and isHeightValid[]) or
#         (InUpperHalf(TX) and GX = 1) or
#         (TX = 1 and InUpperHalf(GX)) or
#         (InLowerHalf(TX) and InLowerHalf(GX) and not isHeightValid[])
#     ):
#         Print("→ RIGHT HALF", ?Duration := 6.0)
#         set PossibleZones += array{zone.RightHalf}

#     # ==================== EJE Y - ABAJO / ARRIBA ====================
#     # LowerHalf: jugador está abajo
#     if (
#         (InUpperHalf(TY) and InUpperHalf(GY) and isHeightValid[]) or
#         (InUpperHalf(TY) and GY = 1) or
#         (TY = 1 and InUpperHalf(GY)) or
#         (InLowerHalf(TY) and InLowerHalf(GY) and not isHeightValid[])
#     ):
#         Print("→ LOWER HALF", ?Duration := 6.0)
#         set PossibleZones += array{zone.LowerHalf}

#     # UpperHalf: jugador está arriba
#     if (
#         (InLowerHalf(TY) and InLowerHalf(GY) and isHeightValid[]) or
#         (InLowerHalf(TY) and GY = 2) or
#         (TY = 2 and InLowerHalf(GY)) or
#         (InUpperHalf(TY) and InUpperHalf(GY) and not isHeightValid[])
#     ):
#         Print("→ UPPER HALF", ?Duration := 6.0)
#         set PossibleZones += array{zone.UpperHalf}

#     return PossibleZones























# EvaluatePossibleZones(TargetGridPos: tuple(int, int), GuardGridPos: tuple(int, int))<suspends>: []zone =
#     var PossibleZones: [zone] = []  # Usamos slice literal directo, más eficiente

#     # Early exit si hay bodyblock
#     if (IsBodyBlock[]):
#         Print("BodyBlock detectado → manteniendo zona actual", ?Duration := 4.0)
#         set BodyBlockDetected = true
#         return []

#     # Solo evaluamos zonas si el jugador está detectado
#     if (not PlayerDetected?):
#         return []

#     Print("Evaluando zonas de cobertura para objetivo en {TargetGridPos}...", ?Duration := 3.0)

#     # Desempaquetamos para legibilidad
#     let (TargetX, TargetY) := TargetGridPos
#     let (GuardX,  GuardY)  := GuardGrid

#     # Helpers limpios y reutilizables
#     IsInLowerHalf(Pos: int): bool = Pos <= 1
#     IsInUpperHalf(Pos: int): bool = Pos >= 2
 
#     HeightValid: bool = isHeightValid[]

#     # === EJE X - IZQUIERDA / DERECHA ===
#     if (
#         (IsInLowerHalf(TargetX) and IsInLowerHalf(GuardX) and HeightValid) or
#         (IsInLowerHalf(TargetX) and GuardX = 2) or
#         (TargetX = 2 and IsInLowerHalf(GuardX)) or
#         (IsInUpperHalf(TargetX) and IsInUpperHalf(GuardX) and not HeightValid)
#     ):
#         PossibleZones += zone.LeftHalf
#         Print("→ Zona detectada: LEFT HALF", ?Duration := 3.0)

#     if (
#         (IsInUpperHalf(TargetX) and IsInUpperHalf(GuardX) and HeightValid) or
#         (IsInUpperHalf(TargetX) and GuardX = 1) or
#         (TargetX = 1 and IsInUpperHalf(GuardX)) or
#         (IsInLowerHalf(TargetX) and IsInLowerHalf(GuardX) and not HeightValid)
#     ):
#         PossibleZones += zone.RightHalf
#         Print("→ Zona detectada: RIGHT HALF", ?Duration := 3.0)

#     # === EJE Y - ARRIBA / ABAJO ===
#     if (
#         (IsInUpperHalf(TargetY) and IsInUpperHalf(GuardY) and HeightValid) or
#         (IsInUpperHalf(TargetY) and GuardY = 1) or
#         (IsInLowerHalf(TargetY) and IsInLowerHalf(GuardY) and not HeightValid)
#     ):
#         PossibleZones += zone.LowerHalf
#         Print("→ Zona detectada: LOWER HALF", ?Duration := 3.0)

#     if (
#         (IsInLowerHalf(TargetY) and IsInLowerHalf(GuardY) and HeightValid) or
#         (IsInLowerHalf(TargetY) and GuardY = 2) or
#         (IsInUpperHalf(TargetY) and IsInUpperHalf(GuardY) and not HeightValid)
#     ):
#         PossibleZones += zone.UpperHalf
#         Print("→ Zona detectada: UPPER HALF", ?Duration := 3.0)

#     # Opcional: evitar duplicados (por si en futuro se cruzan reglas)
#     return PossibleZones.Distinct()