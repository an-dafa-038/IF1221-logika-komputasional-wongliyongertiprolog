player_action :-
    \+ in_battle,
    !.

player_action:-
    current_pokemon(PokeID),
    tick_status_effects,
    check_faint(PokeID),
    reduce_cooldowns(PokeID),
    write('--- Giliran kamu ---'), nl,
    write('Pilih aksi:'), nl,
    write('- attack'), nl,
    write('- defend'), nl,
    write('- skill(<indeks-skill>)'), nl,

    call_action.

call_action:-
    read(Action),
    functor(Action, ActionType, _),
    (
        member(ActionType, [attack, defend, skill]),
        call(Action)
    ;
        write('Aksi tidak valid, coba lagi.'), nl,
        call_action
    ).

attack :-
    in_battle,
    current_pokemon(PokeID),
    pokemon_enemy(EnemyID),
    species(PokeID, PokeName),
    species(EnemyID, EnemyName),
    stats(PokeID, _, Atk, _),
    stats(EnemyID, _, _, Def),
    type(EnemyID, TargetType),

    PowerSkill = 1,
    SkillType = attack,

    damage_calculation(PowerSkill, Atk, Def, SkillType, TargetType, Damage),
    deal_damage(EnemyID, Damage),

    stats(EnemyID,NewHP,_,_),
    base_stats(EnemyID,MaxHP,_,_),
    format('~w menyerang ~w!~n', [PokeName, EnemyName]),
    format('Damage: ~w~n', [Damage]),
    format('HP ~w tersisa: ~w/~w.~n', [EnemyName, NewHP, MaxHP]),
    nl,
    check_faint(EnemyID),
    (in_battle, write('(Giliran monster lawan...)'), nl ; true).

defend :-
    in_battle,
    current_pokemon(PokeID),
    species(PokeID, PokeName),
    stats(PokeID,_,_,Def),
    NewDef is Def * 1.3,
    retract(stats(PokeID, HP, Atk, Def)),
    assertz(stats(PokeID, HP, Atk, NewDef)),

    format('~w dalam posisi bertahan! Defense naik 30%% untuk 1 turn.~n', [PokeName]), nl,
    write('(Giliran monster lawan.)'), nl.

skill(Index) :-
    in_battle,
    current_pokemon(PokeID),
    skills(PokeID, SkillList),
    length(SkillList, Len),
    (
        Index > Len ; Index < 1
    ),
    write('Skill tidak tersedia.'), nl, 
    write('Silakan coba aksi lain.'), nl,
    call_action, !.

skill(Index) :-
    in_battle,
    current_pokemon(PokeID),
    skills(PokeID, SkillList),
    nth1(Index, SkillList, SkillName),
    cooldown(PokeID, SkillName, T),
    T > 0,
    format('Skill "~w" sedang cooldown selama ~w turn lagi.~n', [SkillName, T]),
    write('Silakan coba aksi lain.'),
    call_action, !.

skill(Index) :-
    in_battle,
    current_pokemon(PokeID),
    species(PokeID, PokeName),
    skills(PokeID, SkillList),
    nth1(Index, SkillList, SkillName),

    skill(SkillName, SkillType, Power, Effect, Cooldown),
    stats(PokeID, _, Atk, _),
    pokemon_enemy(EnemyID),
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
    nl,
    check_faint(EnemyID),
    (in_battle, write('(Giliran monster lawan...)'), nl ; true).