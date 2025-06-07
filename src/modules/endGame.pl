% endGame.pl

:- dynamic(in_endgame/0).
:- dynamic(mewtwo_id/1).

:- discontiguous(battle_loop/0).
:- discontiguous(endgame_victory/0).
:- discontiguous(endgame_defeat/0).

% Cek pemicu endgame (saat turn habis)
check_endgame_trigger :-
    pemain(_, _, _, Moves),
    Moves =< 0,
    \+ in_endgame,
    start_endgame.

% Memulai pertarungan akhir: melawan Mewtwo
start_endgame :-
    assertz(in_endgame),
    assertz(phase(battling)),
    nl,
    write('Turn kamu telah habis...'), nl,
    write('Suasana menjadi hening dan angin mulai berhembus aneh...'), nl,
    write('Sebuah aura misterius menyelimuti udara...'), nl,
    write('Mewtwo muncul!'), nl, nl,
    sleep(1),
    write('Kegelapan menyelimuti arena...'), nl,
    sleep(1),
    write('Langit bergetar dan cahaya ungu menyala terang...'), nl,
    sleep(1),
    write('Seekor Pokemon legendaris muncul... MEWTWO!'), nl,
    sleep(1),
    generate_mewtwo(ID),
    assertz(pokemon_enemy(ID)),
    assertz(mewtwo_id(ID)),
    pilih_pokemon.

% Buat Mewtwo dengan spesifikasi akhir
generate_mewtwo(ID) :-
    generate_id(ID),
    Species = mewtwo,
    Level = 20,
    Type = psychic,
    HP = 250,
    Atk = 300,
    Def = 250,
    Skills = [psychic_blast, mind_shock],
    assertz(species(ID, Species)),
    assertz(level(ID, Level)),
    assertz(type(ID, Type)),
    assertz(rarity(ID, legendary)),
    assertz(stats(ID, HP, Atk, Def)),
    assertz(skills(ID, Skills)).

% battle_loop khusus untuk Endgame melawan Mewtwo
battle_loop :-
    phase(battling),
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

% Cek apakah pemain masih punya Pokémon hidup
has_backup_pokemon :-
    findall(ID, (party(_,ID), ID \= none), Party),
    filter_alive(Party, Alive),
    Alive \= [].

% Skenario kemenangan
endgame_victory :-
    nl,
    write('Mewtwo mengeluarkan raungan terakhirnya sebelum menghilang ke cahaya...'), nl,
    sleep(1),
    write('Kamu telah menyelamatkan dunia Pokemon dari ancaman Mewtwo!'), nl,
    sleep(1),
    write('SELAMAT, KAMU MENANGKAN PERTARUNGAN AKHIR!'), nl,
    endgame_cleanup.

% Skenario kekalahan
endgame_defeat :-
    nl,
    write('Kamu telah kehabisan semua Pokémon...'), nl,
    sleep(1),
    write('Mewtwo mendominasi pertarungan dan menghilang dengan kekuatannya...'), nl,
    sleep(1),
    write('Dunia Pokemon kembali dalam bahaya...'), nl,
    write('KAMU GAGAL MENGALAHKAN MEWTWO!'), nl,
    endgame_cleanup.

% Reset semua state setelah endgame
endgame_cleanup :-
    retractall(phase(battling)),
    retractall(in_endgame),
    retractall(pokemon_enemy(_)),
    retractall(current_pokemon(_)),
    retractall(mewtwo_id(_)),
    retractall(status_effect(_, _, _, _)),
    retractall(cooldown(_, _, _)),
    retractall(stats(_, _, _, _)),
    retractall(skills(_, _)).
