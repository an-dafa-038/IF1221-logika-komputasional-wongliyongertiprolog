% endGame.pl

:- dynamic(in_endgame/0).
:- dynamic(mewtwo_id/1).

:- discontiguous(battle_loop/0).
:- discontiguous(endgame_victory/0).
:- discontiguous(endgame_defeat/0).

% Cek apakah game harus masuk ke endgame
check_endgame_trigger :-
    pemain(_, _, _, Moves),
    Moves =< 0,
    \+ in_endgame,
    start_endgame.

% Inisialisasi endgame: pertarungan melawan Mewtwo
start_endgame :-
    assertz(in_endgame),
    assertz(in_battle),
    write('Kegelapan menyelimuti arena...'), nl,
    sleep(1),
    write('Langit bergetar dan cahaya ungu menyala terang...'), nl,
    sleep(1),
    write('Seekor Pokémon legendaris muncul... MEWTWO!'), nl,
    sleep(1),
    generate_mewtwo(ID),
    assertz(pokemon_enemy(ID)),
    assertz(mewtwo_id(ID)),
    pilih_pokemon.

% Spesifikasi stat Mewtwo (Level 20)
generate_mewtwo(ID) :-
    generate_id(ID),
    Species = mewtwo,
    Level = 20,
    Type = psychic,
    HP = 250,
    Atk = 300,
    Def = 250,
    Skills = [skill(1, psychic_blast), skill(5, mind_shock)],
    assertz(species(ID, Species)),
    assertz(level(ID, Level)),
    assertz(type(ID, Type)),
    assertz(rarity(ID, legendary)),
    assertz(stats(ID, HP, Atk, Def)),
    assertz(skills(ID, Skills)).

% battle_loop override khusus Endgame
battle_loop :-
    in_battle,
    current_pokemon(Player),
    pokemon_enemy(Enemy),
    stats(Player, HP1, _, _),
    stats(Enemy, HP2, _, _),
    HP1 > 0,
    HP2 > 0,
    !,
    player_action,
    enemy_action,
    battle_loop.

battle_loop :-
    in_endgame,
    mewtwo_id(ID),
    stats(ID, HP, _, _),
    (
        HP =< 0 ->
            endgame_victory
    ;
        current_pokemon(Player),
        stats(Player, PHP, _, _),
        PHP =< 0,
        \+ has_backup_pokemon ->
            endgame_defeat
    ;
        battle_loop
    ).

% Cek jika pemain masih punya Pokémon aktif
has_backup_pokemon :-
    player_party(Party),
    filter_alive(Party, Alive),
    Alive \= [].

% Narasi kemenangan melawan Mewtwo
endgame_victory :-
    write('Mewtwo mengeluarkan raungan terakhirnya sebelum menghilang ke cahaya...'), nl,
    sleep(1),
    write('Kamu telah menyelamatkan dunia Pokémon dari ancaman Mewtwo!'), nl,
    sleep(1),
    write('SELAMAT, KAMU MENANGKAN PERTARUNGAN AKHIR!'), nl,
    endgame_cleanup.

% Narasi kekalahan melawan Mewtwo
endgame_defeat :-
    write('Kamu telah kehabisan semua Pokémon...'), nl,
    sleep(1),
    write('Mewtwo mendominasi pertarungan dan menghilang dengan kekuatannya...'), nl,
    sleep(1),
    write('Dunia Pokémon kembali dalam bahaya...'), nl,
    write('KAMU GAGAL MENGALAHKAN MEWTWO!'), nl,
    endgame_cleanup.

% Reset semua kondisi endgame
endgame_cleanup :-
    retractall(in_battle),
    retractall(in_endgame),
    retractall(pokemon_enemy(_)),
    retractall(current_pokemon(_)),
    retractall(mewtwo_id(_)),
    retractall(status_effect(_, _, _, _)),
    retractall(cooldown(_, _, _)),
    retractall(stats(_, _, _, _)),
    retractall(skills(_, _)).