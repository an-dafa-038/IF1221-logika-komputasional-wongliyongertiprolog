% Rule untuk mereset state game
resetGame :-
    (
        phase(_),
        write('Apakah anda yakin untuk menghapus kemajuan permainan dan kembali ke menu awal?'),nl,
        write('Ketik y. jika anda yakin dan n. jika tidak'),nl,
        read(Input),
        (
            Input = 'y',
            retractall(pemain(_, _, _, _)),
            retractall(slot(_, _)),
            retractall(party(_, _)),
            retractall(grassPos(_)),
            retractall(commonPokemonPos(_)),
            retractall(phase(_)),
            retractall(pokeCenter(_, _, _)),
            initMainMenu
        ;
            Input = 'n',
            showMap
        )
        
    ;
        \+ phase(_), 
        write('Permainan belum dimulai!'),nl,
        write('Ketik startGame. untuk memulai permainan!'),nl
    ), !.

<<<<<<< Updated upstream
=======
handle_reset_input('y') :-
    retractall(pemain(_, _, _, _)),
    retractall(slot(_, _)),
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

>>>>>>> Stashed changes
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