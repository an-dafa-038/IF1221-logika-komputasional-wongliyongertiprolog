:- dynamic(phase/1).
moveUp :-
    phase(exploring),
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
        healPokemon(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X,Y1),
        showMap,
        cekTurn,
        !
    ;
        Y = 0,
        write('Gagal bergerak ke atas!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).
moveRight :-
    phase(exploring),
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
        healPokemon(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X1,Y),
        showMap,
        cekTurn,
        !
    ;
        X = 7,
        write('Gagal bergerak ke kanan!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).
moveDown :-
    phase(exploring),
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
        healPokemon(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X,Y1),
        showMap,
        cekTurn,
        !
    ;
        Y = 7,
        write('Gagal bergerak ke bawah!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
    !
    ).
moveLeft :-
    phase(exploring),    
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
        healPokemon(0.2,ListOfPlayersPokemon),
        write('HP Pokemon dipulihkan sebanyak 20% dari total max HP masing-masing.'),nl,
        checkpos(X1,Y),
        showMap,
        cekTurn,
        !
    ;
        X = 0,
        write('Gagal bergerak ke kiri!'), nl,
        write('Kamu berada di ujung map, silahkan bergerak ke arah yang berbeda!'),nl,
        !
    ).


checkpos(X,Y):-
    grassPos(ListOfGrassPos),
    (    
        member((X,Y),ListOfGrassPos),
        write('Kamu memasuki semak-semak!'),nl
    ;
        pokeCenter(X,Y,HealLeft),
        (
            HealLeft > 0,
            write('Kamu berada di PokeCenter! Ketik "heal." untuk memulihkan HP seluruh pokemonmu!'),nl,
            write('Perintah Heal akan mengurangi 1 Turn'),nl,
            format('Sisa kesempatan untuk heal : ~w kali~n',[HealLeft])
        ;
            HealLeft = 0,
            write('Kesempatan untuk heal sudah habis! Semoga beruntung!'),nl
        )
        
    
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
<<<<<<< Updated upstream
    write('Persiapkan dirimu!'),nl,
    write('Pertarungan yang epik baru saja dimulai!'),nl,
    retract(phase(exploring)),
    assertz(phase(battling)),
    bertarung,
    retract(phase(battling)),
    assertz(phase(exploring)),
=======

        findall(ID, (party(_,ID), ID \= none), Party),
        filter_alive(Party, AliveList),
        (
            AliveList = [],
            write('Semua Pokemonmu sudah mati! bergerak atau pergi ke PokeCenter untuk mengisi nyawa'),nl,
            write('Pilih opsi:'),nl,
            write('1. Bertarung.'),nl,
            write('2. Tangkap.'),nl,
            write('3. Kabur (noob)'),nl,
            read(Pilihan),
            nl,
            pilih(Pilihan)
        ;
            AliveList \= [],
            write('Persiapkan dirimu!'),nl,
            write('Pertarungan yang epik baru saja dimulai!'),nl,
            retract(phase(exploring)),
            bertarung,
            assertz(phase(exploring))
        ),
>>>>>>> Stashed changes
    !.
pilih(2):-
    write('Kamu memilih menangkap pokemon'),nl,
    tangkap,!.
pilih(3):-
    write('Kamu memilih kabur!'),nl,
    write('Skill issue.'),nl,!.
pilih(_):-
    write('Perintah tidak valid!'),nl,
    write('Pilih opsi:'),nl,
    write('1. Bertarung.'),nl,
    write('2. Tangkap.'),nl,
    write('3. Kabur (noob)'),nl,
    read(Pilihan),
    nl,
    pilih(Pilihan).
    
cekTurn :-
    pemain(_,_,_,0),
    nl,
    write('Turn kamu telah habis...'), nl,
    write('Suasana menjadi hening dan angin mulai berhembus aneh...'), nl,
    write('Sebuah aura misterius menyelimuti udara...'), nl,
    write('Mewtwo muncul!'), nl, nl,
    check_endgame_trigger, !.

cekTurn :-
    pemain(_,_,_,Turn),
    Turn > 0,  !.
