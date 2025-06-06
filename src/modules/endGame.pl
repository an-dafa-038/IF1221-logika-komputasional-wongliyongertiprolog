% endGame.pl

:- dynamic in_endgame/0.
:- dynamic mewtwo_id/1.

:- include('battle.pl').

% Trigger endgame saat moves player = 0
check_endgame_trigger :-
    pemain(_, _, _, Moves),
    Moves =< 0,
    \+ in_endgame,
    start_endgame.

% Inisialisasi pertarungan melawan Mewtwo
start_endgame :-
    assertz(in_endgame),
    write('Kegelapan menyelimuti arena...'), nl,
    sleep(1),
    write('Langit bergetar dan cahaya ungu menyala terang...'), nl,
    sleep(1),
    write('Seekor Pokémon legendaris muncul... Mewtwo!'), nl,
    sleep(1),
    generate_mewtwo(ID),
    assertz(pokemon_enemy(ID)),
    assertz(mewtwo_id(ID)),
    pilih_pokemon.

% Spesifikasi Mewtwo
generate_mewtwo(ID) :-
    generate_id(ID),
    Species = mewtwo,
    Level = 20,
    Type = psychic,
    HP is 120,
    Atk is 40,
    Def is 30,
    Skills = [skill(1,psychic_blast), skill(5,mind_shock)],
    assertz(species(ID, Species)),
    assertz(level(ID, Level)),
    assertz(type(ID, Type)),
    assertz(rarity(ID, legendary)),
    assertz(stats(ID, HP, Atk, Def)),
    assertz(skills(ID, Skills)).

% Override battle_loop untuk akhir game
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
    (HP =< 0 ->
        endgame_victory
    ; 
        current_pokemon(Player),
        stats(Player, PHP, _, _),
        PHP =< 0,
        \+ has_backup_pokemon ->
            endgame_defeat
    ;
        battle_loop).

% Cek jika tidak ada Pokémon hidup lagi
has_backup_pokemon :-
    player_party(Party),
    filter_alive(Party, Alive),
    Alive \= [].

% Skenario menang
endgame_victory :-
    write('Mewtwo mengeluarkan raungan terakhirnya sebelum menghilang ke cahaya...'), nl,
    sleep(1),
    write('Kamu telah menyelamatkan dunia Pokémon dari ancaman Mewtwo!'), nl,
    sleep(1),
    write('SELAMAT, KAMU MENANGKAN PERTARUNGAN AKHIR!'), nl,
    end_game_cleanup.

% Skenario kalah
endgame_defeat :-
    write('Kamu telah kehabisan semua Pokémon...'), nl,
    sleep(1),
    write('Mewtwo mendominasi pertarungan dan menghilang dengan kekuatannya...'), nl,
    sleep(1),
    write('Dunia Pokémon kembali dalam bahaya...'), nl,
    write('KAMU GAGAL MENGALAHKAN MEWTWO!'), nl,
    end_game_cleanup.

% Cleanup state setelah endgame
end_game_cleanup :-
    retractall(in_battle),
    retractall(in_endgame),
    retractall(pokemon_enemy(_)),
    retractall(current_pokemon(_)),
    retractall(mewtwo_id(_)),
    retractall(status_effect(_,_,_,_)),
    retractall(cooldown(_,_,_)),
    retractall(stats(_,_,_,_)),
    retractall(skills(_,_)).