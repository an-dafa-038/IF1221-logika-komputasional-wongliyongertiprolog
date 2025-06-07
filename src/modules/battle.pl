:- dynamic(stats/4). 
:- dynamic(pokemon_enemy/1).
:- dynamic(current_pokemon/1).
:- dynamic(in_battle/0).
:- dynamic(cooldown/3). % cooldown(PokeID, SkillName, TurnLeft)
:- dynamic(temp_def_boost/2).
:- include('playerTurn.pl').
:- include('status.pl').

init_enemy :-
    pemain(_,X,Y,_),
    pokemonPositions(ID,X,Y),
    assertz(pokemon_enemy(ID)).

bertarung :-
    assertz(in_battle),
    init_enemy,
    write('Memulai pertarungan!'), nl,
    pilih_pokemon.

is_alive(ID) :-
    stats(ID,HP,_,_),
    HP > 0.

pilih_pokemon :-
    player_party(Party),
    format('~nPilih nomor pokemon untuk bertarung:~n',[]),
    print_party(Party,1),
    read(Index),
    (
        nth1(Index, Party, ID),
        (
            is_alive(ID),
            retractall(current_pokemon(_)),
            assertz(current_pokemon(ID)),
            id_to_name(ID,Name),
            format('~nKamu memilih ~w sebagai Pokemon utama.~n', [Name]),
            battle_loop
        ;
            id_to_name(ID,Name),
            format('~n~w sudah meninggal, silakan pilih pokemon lain.~n', [Name]), nl,
            pilih_pokemon
        )
    ;
        format('~nInput tidak valid, silakan input ulang.~n',[]),
        pilih_pokemon
    ).

print_party([],_).
print_party([H|T],Index) :-
    stats(H, HP,_,_),
    id_to_name(H,Name),
    format('~d. ~w (HP: ~w)~n', [Index, Name, HP]),
    NextIndex is Index + 1,
    print_party(T,NextIndex).

deal_damage(PokeID, Damage) :-
    stats(PokeID, HP, Atk, Def),
    NewHP is max(0, HP - Damage),
    retract(stats(PokeID, HP, Atk, Def)),
    assertz(stats(PokeID, NewHP, Atk, Def)).

reset_after_battle :-
    forall(
        (stats(ID, HP, _, _), \+ mewtwo_id(ID)),
        ( 
            base_stats(ID, _,ATK,DEF),
            retract(stats(ID, HP, _, _)),
            assertz(stats(ID, HP, ATK, DEF))
        )
    ),
    retractall(in_battle),
    retractall(current_pokemon(_)),
    retractall(pokemon_enemy(_)),
    retractall(status_effect(_,_,_,_)),
    retractall(cooldown(_,_,_)).

battle_loop :-
    \+ in_battle, !.

battle_loop :-
    player_action,
    enemy_action,
    battle_loop.

reduce_cooldowns(ID) :-
    findall((ID, Name, T), cooldown(ID, Name, T), Cooldowns),
    forall(member((ID, Name, T), Cooldowns),
        (
            T1 is T - 1,
            retract(cooldown(ID, Name, T)),
            (T1 > 0, assertz(cooldown(ID, Name, T1)) ; true)
        )
    ).

base_stats(ID,HP,ATK,DEF):-
    species(ID,Species),
    level(ID,Level),
    pokemon_data(Species, _,_, MaxHPLev1,MaxAtkLev1,MaxDefLev1,_),
    HP is MaxHPLev1 + 2 * (Level-1),
    ATK is MaxAtkLev1 + 1 *  (Level-1),
    DEF is MaxDefLev1 + 1 * (Level-1).

end_battle :-
    reset_after_battle,
    write('Pertarungan telah berakhir...'), nl.

change_pokemon :-
    player_party(Party),
    filter_alive(Party, AliveList),
    (
        AliveList = [],
        write('Semua Pokemon kamu sudah kalah...'), nl,
        write('Keluar dari pertarungan...'), nl,
        end_battle 
        ;
        pilih_pokemon
    ).

filter_alive([], []).
filter_alive([H|T], [H|R]) :-
    is_alive(H),
    !,
    filter_alive(T, R).
filter_alive([_|T], R) :-
    filter_alive(T, R).

exp_gain_notification(EnemyID):-
    rarity(EnemyID, EnemyRarity),
    level(EnemyID, EnemyLevel),
    exp_gain_calculation(EnemyRarity, EnemyLevel, GainedExp),
    format('EXP +~d!~n', [GainedExp]).

gain_exp_after_battle(PlayerID, EnemyID) :-
    rarity(EnemyID, EnemyRarity),
    level(EnemyID, EnemyLevel),
    exp_gain_calculation(EnemyRarity, EnemyLevel, GainedExp),

    exp(PlayerID, CurrentExp),
    NewTotalExp is CurrentExp + GainedExp,
    retract(exp(PlayerID, CurrentExp)),
    assertz(exp(PlayerID, NewTotalExp)),

    check_exp_level_up(PlayerID).

check_exp_level_up(ID) :-
    exp(ID, Exp),
    level(ID, Level),
    rarity(ID, Rarity),
    exp_level_up(Rarity, Level, NeededExp),
    (
        Exp >= NeededExp,
            NewExp is Exp - NeededExp,
            retract(exp(ID, Exp)),
            assertz(exp(ID, NewExp)),
            level_up(ID),
            id_to_name(ID,Name),
            NewLevel is Level + 1,
            format('Level up! ~w naik ke level ~d!~n', [Name, NewLevel]),
            check_exp_level_up(ID)  % Cek lagi, bisa jadi naik lebih dari 1 level
        ;
            true
    ).

gain_exp_after_battle_all(EnemyID) :-
    player_party(Party),
    forall(member(PlayerID, Party),
        gain_exp_after_battle(PlayerID, EnemyID)
    ).

check_faint(ID) :-
    stats(ID, HP, _, _),
    (
        HP =< 0,
        handle_faint(ID)
        ;
        true
    ).

% Penanganan saat Pokémon pingsan
handle_faint(ID) :-
    current_pokemon(ID), !,
    id_to_name(ID, Name),
    format('~w telah meninggal :(~n', [Name]),
    change_pokemon.  % Ganti jika player

handle_faint(ID) :-
    pokemon_enemy(ID), !,
    (   
        in_endgame, mewtwo_id(ID) ->
        gain_exp_after_battle_all(ID),
        endgame_victory
    ;
        % Jika bukan endgame, jalankan normal
        id_to_name(ID, Name),
        format('~w dikalahkan! ~n', [Name]),
        exp_gain_notification(ID),
        gain_exp_after_battle_all(ID),
        format('Apakah kamu ingin menangkap ~w yang telah dikalahkan? [y/n] ~n', [Name]),
        read(Pilihan),
        (
            Pilihan = 'y', 
            tangkap_battle 
        ; 
            true
        ),
        (pokemonPositions(ID,X,Y) -> 
            retract(pokemonPositions(ID,X,Y)),
            (commonPokemonPos(Pos),
             member((X,Y),Pos),
             delete(Pos, (X,Y), Rest),
             retract(commonPokemonPos(Pos)),
             assertz(commonPokemonPos(Rest))
             ;
             true)
        ; true),
        remove_pokemonPos(ID),
        end_battle
    ).


tangkap_battle :-
    pemain(_,X,Y, _),
    pokemonPositions(ID,X,Y),
    rarity(ID, Rarity),
    (
        Rarity = 'common',
        random(0,35,Rate),
        Chance is Rate + 40
    ;
        Rarity = 'rare',
        random(0,35,Rate),
        Chance is Rate + 30
    ;   
        Rarity = 'epic',
        random(0,35,Rate),
        Chance is Rate + 25
    ;
        Rarity = 'legendary',
        random(0,35,Rate),
        Chance is Rate + 20 
    ),
    format('Hasil catch rate: ~w~n',[Chance]),
    (
        Chance > 50,
        id_to_name(ID, Name),
        format('Kamu berhasil menangkap ~w!~n',[Name]),
        playersPokemon(ListOfPlayersPokemon),
        append(ListOfPlayersPokemon, [ID], NewList),
        retract(playersPokemon(ListOfPlayersPokemon)),
        assertz(playersPokemon(NewList))
    ;
        Chance =< 50,
        id_to_name(ID,Name),
        format('Kamu gagal menangkap ~w!~n', [Name])
    ).

reset_defend(PokeID) :-
    (
    temp_def_boost(PokeID, OriginalDef),
    stats(PokeID, HP, Atk, _BoostedDef),
    retract(stats(PokeID, HP, Atk, _)),
    assertz(stats(PokeID, HP, Atk, OriginalDef)),
    retract(temp_def_boost(PokeID, OriginalDef))
    ;
    true
    ).

remove_pokemonPos(ID) :-
    pokemonPositions(ID,X,Y),
    retract(pokemonPositions(ID,X,Y)),
    (
        commonPokemonPos(Pos),
        member((X,Y),Pos),
        delete(Pos, (X,Y), Rest),
        retract(commonPokemonPos(Pos)),
        assertz(commonPokemonPos(Rest))
        ;
        !
    ).
