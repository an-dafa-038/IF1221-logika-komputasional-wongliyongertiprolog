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