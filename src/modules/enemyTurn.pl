enemy_action :-
    \+ phase(battling), !.

enemy_action :-
    pokemon_enemy(EnemyID),
    reset_defend(EnemyID),
    tick_status_effects,
    check_faint(EnemyID),
    reduce_cooldowns(EnemyID),
    random(0, 101, R),
    (
        R =< 25 -> enemy_attack
      ; R =< 50 -> enemy_defend
      ; R =< 75 -> try_enemy_skill(1)
      ;            try_enemy_skill(2)
    ).

try_enemy_skill(Index) :-
    pokemon_enemy(EnemyID),
    skills(EnemyID, SkillList),
    length(SkillList, Len),
    ( Index =< Len,
        nth1(Index, SkillList, SkillName),
        (
            cooldown(EnemyID, SkillName, T),
            T > 0 -> enemy_attack
          ; enemy_skill(Index)
        )
    ;
        enemy_attack
    ).

enemy_attack :-
    phase(battling),
    current_pokemon(PokeID),
    (
        check_blocking_status(PokeID)
    ;
        pokemon_enemy(EnemyID),
        id_to_name(PokeID, PokeName),
        id_to_name(EnemyID, EnemyName),
        stats(EnemyID, _, Atk, _),
        stats(PokeID, _, _, Def),
        type(PokeID, TargetType),
        damage_calculation(1, Atk, Def, attack, TargetType, Damage),
        deal_damage(PokeID, Damage),
        stats(PokeID, NewHP, _, _),
        base_stats(PokeID, MaxHP, _, _),
        format('~n~w menyerang ~w!~n', [EnemyName, PokeName]),
        format('Damage: ~w~n', [Damage]),
        format('HP ~w tersisa: ~w/~w.~n', [PokeName, NewHP, MaxHP]),
        check_faint(PokeID)
    ).

enemy_defend :-
    phase(battling),
    pokemon_enemy(PokeID),
    (
        check_blocking_status(PokeID)
    ;
        id_to_name(PokeID, PokeName),
        stats(PokeID, _, _, Def),
        NewDef is Def * 1.3,
        retract(stats(PokeID, HP, Atk, Def)),
        assertz(stats(PokeID, HP, Atk, NewDef)),
        assertz(temp_def_boost(PokeID, Def)),
        format('~n~w dalam posisi bertahan! Defense naik 30%% untuk 1 turn.~n', [PokeName]), nl
    ).

enemy_skill(Index) :-
    phase(battling),
    pokemon_enemy(PokeID),
    (
        check_blocking_status(PokeID)
    ;
        id_to_name(PokeID, PokeName),
        skills(PokeID, SkillList),
        nth1(Index, SkillList, SkillName),
        skill(SkillName, SkillType, Power, Effect, Cooldown),
        stats(PokeID, _, Atk, _),
        format('~n~w menggunakan skill "~w"!~n', [PokeName, SkillName]),

        (
            Effect = area_damage ->
                forall(
                    (party(_, TargetID), TargetID \= none, is_alive(TargetID)),
                    (
                        stats(TargetID, _, _, Def),
                        type(TargetID, TargetType),
                        id_to_name(TargetID, TargetName),
                        damage_calculation(Power, Atk, Def, SkillType, TargetType, Damage),
                        deal_damage(TargetID, Damage),
                        stats(TargetID, NewHP, _, _),
                        base_stats(TargetID, MaxHP, _, _),
                        format('~w menerima ~d damage dari AoE! (HP: ~d/~d)~n', [TargetName, Damage, NewHP, MaxHP])
                    )
                ),
                (
                    has_backup_pokemon
                ;
                    endgame_defeat
                )
        ;
            Effect = heal,
            apply_heal(PokeID),
            current_pokemon(TargetID),
            stats(TargetID, NewHP, _, _),
            base_stats(TargetID, MaxHP, _, _),
            format('HP ~w tersisa: ~w/~w.~n', [TargetName, NewHP, MaxHP]),
            check_faint(TargetID)
        ;
            % Efek biasa: target tunggal
            current_pokemon(TargetID),
            stats(TargetID, _, _, Def),
            type(TargetID, TargetType),
            id_to_name(TargetID, TargetName),
            damage_calculation(Power, Atk, Def, SkillType, TargetType, Damage),
            deal_damage(TargetID, Damage),
            format('~w menghasilkan damage sebesar ~w.~n', [PokeName, Damage]),
            apply_status(TargetID, Effect),
            stats(TargetID, NewHP, _, _),
            base_stats(TargetID, MaxHP, _, _),
            format('HP ~w tersisa: ~w/~w.~n', [TargetName, NewHP, MaxHP]),
            check_faint(TargetID)
        ),
        assertz(cooldown(PokeID, SkillName, Cooldown)), nl
    ).