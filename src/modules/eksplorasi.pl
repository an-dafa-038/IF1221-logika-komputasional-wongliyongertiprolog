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
        write('Kamu memasuki semak-semak!'),nl,
        sleep(2)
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
        write('Who \'s that Pokemon!?'),nl,
        sleep(1),
        species(ID,Name),
        draw_pokemon(Name),
        format('Kamu menemukan ~w! Pilih opsi:~n1. Bertarung~n2. Tangkap~n3. Kabur (noob)~n',[Name]),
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
    retract(phase(exploring)),
    assertz(phase(battling)),
    bertarung,
    retract(phase(battling)),
    assertz(phase(exploring)),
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
<<<<<<< Updated upstream
=======
    nl,
    write('Kamu telah menggunakan semua Turn-mu....'), nl,
    sleep(2),
    write('Suasana menjadi hening dan angin mulai berhembus aneh...'), nl,
    sleep(2),
    write('Sebuah aura misterius menyelimuti udara...'), nl,
    sleep(2),
    write('BAMMM!!!!!!'),nl,
    sleep(2),
    write('Suatu benda jatuh dari langit dengan suara keras yang memekakkan telingamu!'),nl,
    sleep(2),
    write('Kamu melihatnya... Sang Legenda...'),nl,
    sleep(4),
    write('Mewtwo!'), nl, nl,
    draw_pokemon(mewtwo),
>>>>>>> Stashed changes
    check_endgame_trigger, !.

cekTurn :-
    pemain(_,_,_,Turn),
    Turn > 0,  !.
