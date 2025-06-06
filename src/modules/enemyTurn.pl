enemy_action :-
    \+ in_battle,
    !.

enemy_action :-
    pokemon_enemy(EnemyID),
    tick_status_effects,
    check_faint(EnemyID),
    reduce_cooldowns(EnemyID),
    random(0,101,R),
    (
        R =< 25,
        enemy_attack
        ;
        R =< 50,
        enemy_defend
        ;
        R =< 75,
        try_enemy_skill(1)
        ;
        R =< 100,
        try_enemy_skill(2)
    ).

try_enemy_skill(Index):-
    pokemon_enemy(EnemyID),
    skills(EnemyID, SkillList),
    length(SkillList, Len),
    ( Index =< Len,
        nth1(Index, SkillList, SkillName),
        ( 
            cooldown(EnemyID, SkillName, T), 
            T > 0,
            enemy_attack
        ;
            enemy_skill(Index)
        )
    ;   
        enemy_attack
    ).

enemy_attack :-
    in_battle,
    current_pokemon(PokeID),
    pokemon_enemy(EnemyID),
    species(PokeID, PokeName),
    species(EnemyID, EnemyName),
    stats(EnemyID, _, Atk, _),
    stats(PokeID, _, _, Def),
    type(PokeID, TargetType),

    PowerSkill = 1,
    SkillType = attack,

    damage_calculation(PowerSkill, Atk, Def, SkillType, TargetType, Damage),
    deal_damage(PokeID, Damage),

    stats(PokeID,NewHP,_,_),
    base_stats(PokeID,MaxHP,_,_),
    format('~w menyerang ~w!~n', [EnemyName, PokeName]),
    format('Damage: ~w~n', [Damage]),
    format('HP ~w tersisa: ~w/~w.~n', [PokeName, NewHP, MaxHP]),
    check_faint(PokeID).

enemy_defend :-
    in_battle,
    pokemon_enemy(PokeID),
    species(PokeID, PokeName),
    stats(PokeID,_,_,Def),
    NewDef is Def * 1.3,
    retract(stats(PokeID, HP, Atk, Def)),
    assertz(stats(PokeID, HP, Atk, NewDef)),

    format('~w dalam posisi bertahan! Defense naik 30%% untuk 1 turn.~n', [PokeName]), nl.

enemy_skill(Index) :-
    in_battle,
    pokemon_enemy(PokeID),
    species(PokeID, PokeName),
    skills(PokeID, SkillList),
    nth1(Index, SkillList, SkillName),

    skill(SkillName, SkillType, Power, Effect, Cooldown),
    stats(PokeID, _, Atk, _),
    current_pokemon(EnemyID),
    stats(EnemyID, _, _, Def),
    type(EnemyID, TargetType),
    species(EnemyID,EnemyName),

    damage_calculation(Power, Atk, Def, SkillType, TargetType, Damage),
    deal_damage(EnemyID, Damage),

    format('~w menggunakan skill "~w"!~n', [PokeName, SkillName]),
    (
        Effect = heal,
        apply_status(PokeID, Effect),
        assertz(status_effect(PokeID, heal, 1, tidur))
    ;
        format('~w menghasilkan damage sebesar ~w.~n', [PokeName, Damage]),
        apply_status(EnemyID, Effect)
    ),

    assertz(cooldown(PokeID, SkillName, Cooldown)),

    stats(EnemyID,NewHP,_,_),
    base_stats(EnemyID,MaxHP,_,_),
    format('HP ~w tersisa: ~w/~w.~n', [EnemyName, NewHP, MaxHP]),
    check_faint(EnemyID).
