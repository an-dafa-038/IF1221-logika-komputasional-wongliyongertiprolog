tangkap :-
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
        write('Kamu berhasil menangkap pokemon!'),
        retract(pokemonPositions(ID,X,Y)),
        playersPokemon(ListOfPlayersPokemon),
        append(ListOfPlayersPokemon, [ID], NewList),
        retract(playersPokemon(ListOfPlayersPokemon)),
        assertz(playersPokemon(NewList)),

        (
            commonPokemonPos(Pos),
            member((X,Y),Pos),
            delete(Pos, (X,Y), Rest),
            retract(commonPokemonPos(Pos)),
            assertz(commonPokemonPos(Rest))
        ;
            !
        )
    ;
        Chance =< 50,
        write('Kamu gagal menangkap pokemon!'),nl,
        write('Persiapkan dirimu!'),nl,
        write('Pertarungan yang epik baru saja dimulai!'),nl,
        bertarung
    ),!.
    

