player_library:=class<unique>():
    Languages:[]string=array{
        "English" 
        "Русский" 
        "Português" 
        "Polski" 
        "Español" 
        "Italiano"
        "Deutsch"
        "Français" 
        "Türkçe" 
    }

    ########### Select Language ###########
    ChooseLanguageMap:[string]string= map{
        "English" => "Choose your language",
        "Русский" => "Выберите язык",
        "Português" => "Escolha seu idioma",
        "Polski" => "Wybierz swój język",
        "Español" => "Elige tu idioma",
        "Italiano" => "Scegli la tua lingua",
        "Deutsch" => "Wähle deine Sprache",
        "Français" => "Choisissez votre langue",
        "Türkçe" => "Dilinizi seçin"
    }

    SaveMap:[string]string= map{
        "English" => "Save",  #
        "Русский" => "Сохранить", #
        "Português" => "Salvar", #
        "Polski" => "Zapisz", #
        "Español" => "Guardar", #
        "Italiano" => "Salvare", #
        "Deutsch" => "Speichern", #
        "Français" => "Enregistrer", 
        "Türkçe" => "Kaydet"         #
    }

    SelectedMap:[string]string=map{
        "English" => "Selected",  #
        "Русский" => "Выбрано", #
        "Português" => "Selecionada", # 11
        "Polski" => "Wybrana", #
        "Español" => "Seleccionada", # 12
        "Italiano" => "Selezionata", # 11
        "Deutsch" => "Ausgewählt", # 10
        "Français" => "Sélectionnée", # 12
        "Türkçe" => "Seçildi"             
    }
    ##########################################

    ############# Main Interface #############
    #Navigation
    GetNavigatonMaps():[string][string]string=
        NavigatonMap:[string][string]string=map{
        "Configuration"=>SettingsMap
        "Favorites"=>FavoritesMap
        "RoutineNav"=>RoutineNavMap
        }

    SettingsMap:[string]string= map{ #13
        "English" => "Settings", #8
        "Русский" => "Настройки", #9
        "Português" => "Configurações", #13
        "Polski" => "Ustawienia", #10
        "Español" => "Configuración", #13
        "Italiano" => "Impostazioni", #12
        "Deutsch" => "Einstellungen",#13
        "Français" => "Paramètres",#10
        "Türkçe" => "Ayarlar"#7
    }
    
    FavoritesMap:[string]string= map{ #9
    "English" => "Favorites", #9
    "Русский" => "Избранное", #9
    "Português" => "Favoritos", #9
    "Polski" => "Ulubione", #8
    "Español" => "Favoritos", #9
    "Italiano" => "Preferiti", #9
    "Deutsch" => "Favoriten", #9
    "Français" => "Favoris", #7
    "Türkçe" => "Favoriler" #9
    }

    RoutineNavMap:[string]string= map{ #22 #Francais
        "English" => "Playlist", #9
        "Русский" => "Тренировочная рутина", #20
        "Português" => "Rotina", #6
        "Polski" => "Rutyna", #6
        "Español" => "Rutina",#6
        "Italiano" => "Routine",#7
        "Deutsch" => "Trainingsroutine",#16
        "Français" => "Routine d'entraînement",#22
        "Türkçe" => "Antrenman Rutini"#16
    }

    BackMap:[string]string=map{
        "English" =>"Back"
        "Русский" =>"Назад"
        "Português"=> "Voltar"
        "Polski" =>"Wstecz"
        "Español" =>"Volver"
        "Italiano" =>"Indietro"
        "Deutsch" =>"Zurück"
        "Français" =>"Retour"
        "Türkçe" =>"Geri"
    }

#ScenarioPanel
        #Me dio un buen contexto para las respectivas traducciones
    GetScenarioPanelMaps():[string][string]string=
        ScenarioPanelMap:[string][string]string=map{
        "Targets"=>TargetsMap
        "Time"=>TimeMap
        "Play"=>PlayMap
        "Favorite"=>FavoriteMap
        "Routine"=>RoutineMap
        }
    TargetsMap:[string]string= map{ # 9 Español
        "English"   => "Targets", #7
        "Русский"   => "Цели", #4
        "Português" => "Alvos",#5
        "Polski"    => "Cele", #4
        "Español"   => "Objetivos",#9
        "Italiano"  => "Bersagli",#8
        "Deutsch"   => "Ziele",#5
        "Français"  => "Cibles",#6
        "Türkçe"    => "Hedefler"#8
    }

    TimeMap:[string]string=map{ #6 español
        "English" => "Time", #4
        "Русский" => "Время", #5
        "Português" => "Tempo",#5
        "Polski" => "Czas",#4
        "Español" => "Tiempo",#6
        "Italiano" => "Tempo",#5
        "Deutsch" => "Zeit",#4
        "Français" => "Temps",#5
        "Türkçe" => "Zaman"#5
    }

    PlayMap:[string]string = map{  # 7 Italiano, Aleman
        "English"   => "Play", #4
        "Русский"   => "Играть", #6
        "Português" => "Jogar", #5
        "Polski"    => "Graj", #4
        "Español"   => "Jugar", #5
        "Italiano"  => "Giocare", #7
        "Deutsch"   => "Spielen", #7
        "Français"  => "Jouer", #5
        "Türkçe"    => "Oyna" #4
    }

    FavoriteMap:[string]string= map{ #9 Italiano, Ruso
        "English"   => "Favorite", #8
        "Русский"   => "Избранное",#9
        "Português" => "Favorito",#8
        "Polski"    => "Ulubiony",#8
        "Español"   => "Favorito",#8
        "Italiano"  => "Preferito",#9
        "Deutsch"   => "Favorit",#7
        "Français"  => "Favori",#6
        "Türkçe"    => "Favori"#6
    }

    FreeTimeMap:[string]string=map{ #11 Italiano y Ruso
        "English"   => "Free Time", #9
        "Русский"   => "Без времени",#11
        "Português" => "Sem Tempo",#9
        "Polski"    => "Bez Czasu",#9
        "Español"   => "Sin Tiempo",#10
        "Italiano"  => "Senza Tempo",#11
        "Deutsch"   => "Ohne Zeit",#9
        "Français"  => "Sans Temps",#10
        "Türkçe"    => "Zamansız"#8
    }

    RoutineMap:[string]string= map{ #Pendiente
    "English"   => "Routine",
    "Русский"   => "Рутина",
    "Português" => "Rotina",
    "Polski"    => "Trening",
    "Español"   => "Rutina",
    "Italiano"  => "Routine",
    "Deutsch"   => "Routine",
    "Français"  => "Routine",
    "Türkçe"    => "Rutin"
    }


   