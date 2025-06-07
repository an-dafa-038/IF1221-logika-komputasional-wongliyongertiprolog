% heal.pl
% facts dan rule untuk heal.pl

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

% Menyembuhkan satu Pokémon dengan persentase tertentu
healPokemonSingle(ID, HealAmount) :-
    stats(ID, HP, Atk, Def),
    species(ID, Species),
    level(ID, Level),
    pokemon_data(Species, _, _, MaxHPLev1, _, _, _),
    MaxHP is MaxHPLev1 + 2 * (Level - 1),
    AmountToHeal is round(HealAmount * MaxHP),
    NewHP is min(MaxHP, HP + AmountToHeal),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    format('Pokemon ~w disembuhkan sebesar ~w HP!~n', [ID, AmountToHeal]).

% heal_percentage/2 digunakan oleh use_item
item_heal_percentage(potion, 0.2).
item_heal_percentage(super_potion, 0.5).
item_heal_percentage(hyper_potion, 1.0).
