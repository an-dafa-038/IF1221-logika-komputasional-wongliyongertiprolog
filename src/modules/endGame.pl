% endGame.pl

:- dynamic(in_endgame/0).
:- dynamic(mewtwo_id/1).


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
    writeHijau('Turn kamu telah habis...'), nl,
    writeHijau('Suasana menjadi hening dan angin mulai berhembus aneh...'), nl,
    writeHijau('Sebuah aura misterius menyelimuti udara...'), nl,
    sleep(1),
    writeUnguSeram('Kegelapan menyelimuti arena...'), nl,
    sleep(1),
    writeUnguSeram('Langit bergetar dan cahaya ungu menyala terang...'), nl,
    sleep(1),
    writeMerah('BAMMM!!!!!!'),nl,
    sleep(1),
    writeUnguSeram('Suatu benda jatuh dari langit dan menggetarkan arena dengan suara keras yang memekakkan telingamu!'),nl,
    sleep(1),
    writePutihArceus('Seekor Pokemon legendaris muncul'),nl,
    sleep(1), 
    writePutihArceus('.'),nl, 
    sleep(1), 
    writePutihArceus('.'),nl, 
    sleep(1), 
    writePutihArceus('.'),nl,
    sleep(1),
    writeMagenta(' MEWTWO!'), nl,
    draw_pokemon(mewtwo),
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
battle_loop_endgame :-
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
    battle_loop_endgame.

battle_loop_endgame :-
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
        battle_loop_endgame
    ).

% Cek apakah pemain masih punya Pokémon hidup
has_backup_pokemon :-
    findall(ID, (party(_,ID), ID \= none), Party),
    filter_alive(Party, Alive),
    Alive \= [],
    pilih_pokemon.

% Skenario kemenangan
endgame_victory :-
    nl,
    writePutihArceus('Mewtwo mengeluarkan raungan terakhirnya sebelum menghilang ke cahaya...'), nl,
    sleep(1),
    writeGold('Kamu telah menyelamatkan dunia Pokemon dari ancaman Mewtwo!'), nl,
    sleep(1),
    writeKuning('SELAMAT, KAMU MEMENANGKAN PERTARUNGAN AKHIR!'), nl,
    playCreditScene,
    endgame_cleanup.

% Skenario kekalahan
endgame_defeat :-
    nl,
    writeCoklat('Kamu telah kehabisan semua Pokemon...'), nl,
    sleep(1),
    writeCoklat('Mewtwo mendominasi pertarungan dan menghilang dengan kekuatannya...'), nl,
    sleep(1),
    writeCoklat('Dunia Pokemon kembali dalam bahaya...'), nl,
    writeMerah('KAMU GAGAL MENGALAHKAN MEWTWO!'), nl,
    endgame_cleanup,
    defeatMessage.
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
