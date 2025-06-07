player_action :-
    \+ phase(battling),
    !.

player_action:-
    current_pokemon(PokeID),
    reset_defend(PokeID),
    tick_status_effects,
    check_faint(PokeID),
    reduce_cooldowns(PokeID),
    format('~n==============================   Giliran Kamu   ===============================~n',[]),
    write('Pilih aksi yang ingin kamu lakukan:'), nl,
    write('  - attack            : Serangan biasa dengan kekuatan standar'), nl,
    write('  - defend            : Meningkatkan pertahanan sebesar 30% selama 1 giliran'), nl,
    write('  - skill({idxSkill}) : Gunakan skill spesial dengan efek unik (contoh: skill(1))'), nl,
    display_skills(PokeID),

    call_action.

display_skills(PokeID) :-
    skills(PokeID, SkillList),
    format('~n==============================   Daftar Skill   ==============================~n',[]),
    forall(
        nth1(Index, SkillList, SkillName),
        (
            skill(SkillName, Type, Power, Effect, CD),
            CD1 is CD - 1,
            format('  ~d. ~w | Tipe: ~w | Power: ~d | Cooldown: ~d Turn | Efek: ~w~n',
                   [Index, SkillName, Type, Power, CD1, Effect])
        )
    ).

call_action :-
    read(Action),
    functor(Action, ActionType, _),
    (
        member(ActionType, [help, resetGame]) ->
            call(Action),
            call_action  % setelah selesai, minta input aksi lagi (turn belum hangus)
        ;
        member(ActionType, [attack, defend, skill]) ->
            call(Action)  % aksi ini menghabiskan giliran, lanjut ke sistem lain
        ;
        write('Aksi tidak valid, coba lagi.'), nl,
        call_action
    ).

attack :-
    \+ phase(battling),
    format('~nKamu mengayunkan serangan ke udara... tapi tidak ada lawan!~nMasuk dulu ke pertarungan untuk menyerang!~n',[]), !.

attack :-
    phase(battling),
    current_pokemon(PokeID),
    ( check_blocking_status(PokeID)
    ;
    pokemon_enemy(EnemyID),
    id_to_name(PokeID ,PokeName),
    id_to_name(EnemyID ,EnemyName),
    stats(PokeID, _, Atk, _),
    stats(EnemyID, _, _, Def),
    type(EnemyID, TargetType),

    PowerSkill = 1,
    SkillType = attack,

    damage_calculation(PowerSkill, Atk, Def, SkillType, TargetType, Damage),
    deal_damage(EnemyID, Damage),

    stats(EnemyID,NewHP,_,_),
    base_stats(EnemyID,MaxHP,_,_),
    format('~n~w menyerang ~w!~n', [PokeName, EnemyName]),
    format('Damage: ~w~n', [Damage]),
    format('HP ~w tersisa: ~w/~w.~n', [EnemyName, NewHP, MaxHP]),
    nl,
    check_faint(EnemyID),
    (phase(battling), write('(Giliran monster lawan...)'), nl ; true)
    ).

defend :-
    \+ phase(battling),
     format('~nKamu mencoba bertahan dari serangan yang tidak ada...~nMasuk ke pertarungan dulu untuk menggunakan aksi bertahan!~n', []), !.

defend :-
    phase(battling),
    current_pokemon(PokeID),
    (check_blocking_status(PokeID)
    ;
    id_to_name(PokeID , PokeName),
    stats(PokeID,_,_,Def),
    NewDef is Def * 1.3,
    retract(stats(PokeID, HP, Atk, Def)),
    assertz(stats(PokeID, HP, Atk, NewDef)),
    assertz(temp_def_boost(PokeID, Def)),

    format('~n~w dalam posisi bertahan! Defense naik 30%% untuk 1 turn.~n', [PokeName]), nl,
    write('(Giliran monster lawan...)'), nl
    ).

skill(_Index) :-
    \+ phase(battling),
     format('~nKamu mencoba mengeluarkan skill, tapi tidak ada musuh yang terkena!~nKamu harus berada dalam pertarungan untuk menggunakan skill!~n', []), !.

skill(Index) :-
    phase(battling),
    current_pokemon(PokeID),
    skills(PokeID, SkillList),
    length(SkillList, Len),
    (
        Index > Len ; Index < 1
    ),
    format('Skill tidak tersedia.', []), nl, 
    write('Silakan coba aksi lain.'), nl,
    call_action, !.

skill(Index) :-
    phase(battling),
    current_pokemon(PokeID),
    skills(PokeID, SkillList),
    nth1(Index, SkillList, SkillName),
    cooldown(PokeID, SkillName, T),
    T > 0,
    format('~nSkill "~w" sedang cooldown selama ~w turn lagi.~n', [SkillName, T]),
    write('Silakan coba aksi lain.'), nl,
    call_action, !.

skill(Index) :-
    phase(battling),
    current_pokemon(PokeID),
    ( check_blocking_status(PokeID)
    ;
    id_to_name(PokeID, PokeName),
    skills(PokeID, SkillList),
    nth1(Index, SkillList, SkillName),

    skill(SkillName, SkillType, Power, Effect, Cooldown),
    stats(PokeID, _, Atk, _),
    pokemon_enemy(EnemyID),
    stats(EnemyID, _, _, Def),
    type(EnemyID, TargetType),
    id_to_name(EnemyID,EnemyName),

    damage_calculation(Power, Atk, Def, SkillType, TargetType, Damage),
    deal_damage(EnemyID, Damage),

    format('~n~w menggunakan skill "~w"!~n', [PokeName, SkillName]),
    (
        Effect = heal,
        apply_heal(PokeID)
    ;
        format('~w menghasilkan damage sebesar ~w.~n', [PokeName, Damage]),
        apply_status(EnemyID, Effect)
    ),

    assertz(cooldown(PokeID, SkillName, Cooldown)),

    stats(EnemyID,NewHP,_,_),
    base_stats(EnemyID,MaxHP,_,_),
    format('HP ~w tersisa: ~w/~w.~n', [EnemyName, NewHP, MaxHP]),
    nl,
    check_faint(EnemyID),
    (phase(battling), write('(Giliran monster lawan...)'), nl ; true)
    ).