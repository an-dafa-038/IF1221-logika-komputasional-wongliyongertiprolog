% Rule untuk mereset state game
resetGame :-
    (
        phase(_),
        write('Apakah anda yakin untuk menghapus kemajuan permainan dan kembali ke menu awal?'),nl,
        write('Ketik y. jika anda yakin dan n. jika tidak'),nl,
        read(Input),
        handle_reset_input(Input)

    ;
        \+ phase(_), 
        write('Permainan belum dimulai!'),nl,
        write('Ketik startGame. untuk memulai permainan!'),nl
    ), !.

handle_reset_input('y') :-
    retractall(pemain(_, _, _, _)),
    retractall(stats(_,_,_,_)),
    retractall(pokemon_enemy(_)),
    retractall(current_pokemon(_)),
    retractall(cooldown(_,_,_)),
    retractall(temp_def_boost(_,_)),
    retractall(slot(_, _)),
    retractall(in_endgame),
    retractall(status_effect(_,_,_,_)),
    retractall(playersPokemon(_)),
    retractall(exp(_,_)),
    retractall(level(_,_)),
    retractall(rarity(_,_)),
    retractall(type(_,_)),
    retractall(species(_,_)),
    retractall(mewtwo_id(_)),
    retractall(party(_, _)),
    retractall(grassPos(_)),
    retractall(commonPokemonPos(_)),
    retractall(phase(_)),
    retractall(pokemonPositions(_,_,_)),
    retractall(pokeCenter(_, _, _)),
    retract(id_counter(_)),
    assertz(id_counter(1)), 
    initMainMenu.

handle_reset_input('n') :-
    showMap.

handle_reset_input(_) :-
    write('Input tidak dikenali. Ketik y. untuk ya atau n. untuk tidak.'), nl,
    write('Silakan coba lagi.'), nl,
    resetGame.

startGame :-
    (   
        phase(_),
        write('Sudah memasuki permainan! Ketik resetGame. untuk mengulang permainan'),!
    ;
        \+phase(_),
        input_pemain,
        initBag,
        initParty,
        set_pokemon_starter,
        initMap, assertz(phase(exploring)), !
    ).