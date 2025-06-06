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


healPokemon(_,[]):-!.
healPokemon(HealAmount, [ID|Rest]):-
    stats(ID,HP,Atk,Def),
    species(ID, Species),
    level(ID, Level),
    pokemon_data(Species, _, _,MaxHPLev1,_,_,_),
    MaxHP is MaxHPLev1 + 2 * (Level-1), 
    AmountToHeal is round(HealAmount * MaxHP),
    Sum is AmountToHeal + HP,
    (   
        Sum < MaxHP,
        assertz(stats(ID,Sum,Atk,Def)),
        retract(stats(ID,HP,Atk,Def))
    ;
        Sum >= MaxHP,
        assertz(stats(ID,MaxHP,Atk,Def)),
        retract(stats(ID,HP,Atk,Def))
    ),
    healPokemon(HealAmount,Rest).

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
    write('Persiapkan dirimu!'),nl,
    write('Pertarungan yang epik baru saja dimulai!'),nl,
    bertarung,!.
pilih(2):-
    write('Kamu memilih menangkap pokemon'),nl,
    tangkap,!.
pilih(3):-
    write('Kamu memilih kabur!'),nl,
    write('Skill issue.'),nl,!.

heal:-
    pokeCenter(PokeCenterX,PokeCenterY,HealLeft),
    pemain(_,X,Y,Turn),
    (
        X = PokeCenterX,
        Y = PokeCenterY,
        playersPokemon(ListOfPlayersPokemon),
        (
            Turn1 is Turn - 1,
            HealLeft > 0,
            HealLeft1 is HealLeft - 1,
            assertz(pemain(Nama,X,Y,Turn1)),
            retract(pemain(Nama,X,Y,Turn)),
            healPokemon(1.0,ListOfPlayersPokemon),
            assertz(pokeCenter(PokeCenterX,PokeCenterY,HealLeft1)),
            retract(pokeCenter(PokeCenterX,PokeCenterY,HealLeft)),
            write('Seluruh Pokemon dalam deck telah dipulihkan!'),nl,
            format('Sisa kesempatan untuk heal : ~w kali',[HealLeft1]),nl,
            format('Move left: ~w~n', [Turn1]),
            cekTurn,!
        ;
            pemain(_,_,_,0),
            check_endgame_trigger,!
        ;

            HealLeft = 0,
            write('Kesempatan untuk heal sudah habis! Semoga beruntung!'),nl
        )
    ;
        (X =\= PokeCenterX ; Y =\= PokeCenterY),
        write('Kamu sedang tidak berada di PokeCenter!'),nl,
        format('Sisa kesempatan untuk heal : ~w kali~n',[HealLeft])
    ),
    !.
    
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
    format('Sisa turn: ~d~n', [Turn]), !.
