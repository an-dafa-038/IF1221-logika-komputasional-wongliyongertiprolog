moveUp :-
    nl,
    pemain(Nama,X,Y,Turn),
    (
        Y > 0,
        Turn > 0,
        Y1 is Y - 1,
        Turn1 is Turn - 1,
        assertz(pemain(Nama,X,Y1,Turn1)),
        retract(pemain(Nama,X,Y,Turn)),
        playersPokemon(ListOfPlayersPokemon),
        heal(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X,Y1),
        showMap,!
    ;
        Y = 0,
        write('Gagal bergerak ke atas!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).
moveUp :-
    pemain(_,_,_,0),
    finalBoss,!.
moveRight :-
    nl,
    pemain(Nama,X,Y,Turn),
    (
        X < 7,
        Turn > 0,
        X1 is X + 1,
        Turn1 is Turn - 1,
        assertz(pemain(Nama,X1,Y,Turn1)),
        retract(pemain(Nama,X,Y,Turn)),
        playersPokemon(ListOfPlayersPokemon),
        heal(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X1,Y),
        showMap,!
    ;
        X = 7,
        write('Gagal bergerak ke kanan!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).
moveRight:-
    pemain(_,_,_,0),
    finalBoss,!.
moveDown :-
    pemain(Nama,X,Y,Turn),
    nl,
    (
        Y < 7,
        Turn > 0,
        Y1 is Y + 1,
        Turn1 is Turn - 1,
        assertz(pemain(Nama,X,Y1,Turn1)),
        retract(pemain(Nama,X,Y,Turn)),
        playersPokemon(ListOfPlayersPokemon),
        heal(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X,Y1),
        showMap,!
    ;
        Y = 7,
        write('Gagal bergerak ke bawah!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
    !
    ).
moveDown:-
    pemain(_,_,_,0),
    finalBoss,!.
moveLeft :-
    nl,
    pemain(Nama,X,Y,Turn),
    (
        X > 0,
        Turn > 0,
        X1 is X - 1,
        Turn1 is Turn - 1,
        assertz(pemain(Nama,X1,Y,Turn1)),
        retract(pemain(Nama,X,Y,Turn)),
        playersPokemon(ListOfPlayersPokemon),
        playersPokemon(ListOfPlayersPokemon),
        heal(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X1,Y),
        showMap,!
        ;
        X = 0,
        write('Gagal bergerak ke kiri!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).
moveLeft :-
    pemain(_,_,_,0),
    finalBoss,!.

heal(_,[]):-!.
heal(HealAmount, [ID|Rest]):-
    stats(ID,HP,Atk,Def),
    species(ID, Species),
    level(ID, Level),
    pokemon_data(Species, _, _,MaxHPLev1,_,_,_),
    MaxHP is MaxHPLev1 + 2 * (Level-1), 
    (
        AmountToHeal is round(HealAmount*MaxHP),
        AmountToHeal + HP =< MaxHP,
        HP1 is AmountToHeal + HP,
        assertz(stats(ID,HP1,Atk,Def)),
        retract(stats(ID,HP,Atk,Def))
    ;
        assertz(stats(ID,MaxHP,Atk,Def)),
        retract(stats(ID,HP,Atk,Def))
    ),
    heal(HealAmount,Rest).

checkpos(X,Y):-
    grassPos(ListOfGrassPos),
    (    
        member((X,Y),ListOfGrassPos),
        write('Kamu memasuki semak-semak!'),nl
        ;
        \+member((X,Y),ListOfGrassPos),
        nl
    )
    ,
    (
        pokemonPositions(ID,X,Y),
        species(ID, Species),
        pokemon_data(Species,Rarity,_,_,_,_,_),
        format('Kamu menemukan pokemon dengan rarity ~w! Pilih opsi:~n1. Bertarung~n2. Tangkap~n3. Kabur (noob)~n',[Rarity]),
        read(Pilihan),
        nl,
        pilih(Pilihan)
    ;
        member((X,Y),ListOfGrassPos),
        \+pokemonPositions(ID,X,Y),
        write('Sepertinya tidak ada tanda-tanda kehidupan disini...'),nl,!
    ;
        \+member((X,Y),ListOfGrassPos),
        nl,!
    ).

pilih(1):-
    write('Persiapkan dirimu!'),nl,
    write('Pertarungan yang epik baru saja dimulai!'),nl,
    bertarung,!.
pilih(2):-
    write('Kamu memilih menangkap pokemon'),nl,
    tangkap,!.
pilih(3):-
    write('Kamu memilih kabur!'),nl,
    write('Skill issue.'),nl,!.

