% List posisi
:- dynamic(grassPos/1).         % grassPos([ListOfGrassPos])
:- dynamic(commonPokemonPos/1).  % Common_Pokemon_Pos([ListOfCommonPokemonPos])
:- dynamic(pokeCenter/3). % Bonus : pokeCenter(X,Y, HealLeft) posisi pokeCenter
initMap :-
    nl,
    pemain(_,PlayerX,PlayerY,Turn),
    format('Move left: ~w~n', [Turn]),
    generate_random_positions(32, GrassPositions, PlayerX, PlayerY),
    assertz(grassPos(GrassPositions)),
    generate_random_positions(10, Common_Pokemon_Pos, PlayerX, PlayerY),
    assertz(commonPokemonPos(Common_Pokemon_Pos)),
    generate_pokeCenter(Common_Pokemon_Pos,GrassPositions,PlayerX,PlayerY,PokeCenterX,PokeCenterY),
    assertz(pokeCenter(PokeCenterX,PokeCenterY,2)),
    generate_wild_pokemon(19, 0, GrassPositions, Common_Pokemon_Pos),
    draw_scaled_grid(8, 3, 9, GrassPositions, Common_Pokemon_Pos, PlayerX, PlayerY,PokeCenterX,PokeCenterY),
    draw_horizontal_line(8, 9),
    write('Ketik help. untuk melihat perintah yang bisa dijalankan!'),nl,!.
showMap :-
    nl,
    pemain(_,PlayerX,PlayerY,Turn),
    format('Move left: ~w~n', [Turn]),
    grassPos(GrassPositions),
    commonPokemonPos(Common_Pokemon_Pos),
    pokeCenter(PokeCenterX,PokeCenterY,_),
    draw_scaled_grid(8, 3, 9, GrassPositions, Common_Pokemon_Pos, PlayerX, PlayerY,PokeCenterX,PokeCenterY),
    draw_horizontal_line(8, 9), write('Ketik help. untuk melihat perintah yang bisa dijalankan!'),nl,!.
% Generate positions (same as before)
generate_all_positions(PosList, PlayerX, PlayerY) :-
    findall((X,Y), (between(0,7,X), between(0,7,Y), (X =\= PlayerX ; Y =\= PlayerY)), PosList).

shuffle_list([], []).
shuffle_list(List, [Elem|Shuffled]) :-
    length(List, Len),
    Len > 0,
    random(0, Len, Index),
    nth0(Index, List, Elem),
    delete(List, Elem, Rest),
    shuffle_list(Rest, Shuffled).

generate_random_positions(N, Positions, PlayerX, PlayerY) :-
    generate_all_positions(All, PlayerX, PlayerY),
    shuffle_list(All, Shuffled),
    take_n(N, Shuffled, Positions).

take_n(0, _, []) :- !.
take_n(_, [], []) :- !.
take_n(N, [H|T], [H|Rest]) :-
    N1 is N - 1,
    take_n(N1, T, Rest).

generate_pokeCenter(Common_Pokemon_Pos,GrassPositions,PlayerX,PlayerY,PokeCenterX,PokeCenterY):-
    findall((X,Y), (between(0,7,X), between(0,7,Y), (X =\= PlayerX ; Y =\= PlayerY), \+member((X,Y), GrassPositions), \+member((X,Y), Common_Pokemon_Pos)), PosList),
    length(PosList,Len),
    random(0,Len,Index),
    nth0(Index, PosList, (PokeCenterX,PokeCenterY)).
% Draw the full grid, each cell is Width x Height
draw_scaled_grid(0, _, _, _, _, _, _,_,_) :- !.
draw_scaled_grid(N, CellH, CellW, Marks, Common_Pokemon_Pos, PlayerX, PlayerY,PokeCenterX,PokeCenterY) :-
    N > 0,
    draw_horizontal_line(8, CellW),
    RowIndex is 8 - N,
    draw_scaled_row(RowIndex, 8, CellH, CellW, Marks,Common_Pokemon_Pos, PlayerX, PlayerY,PokeCenterX,PokeCenterY),
    N1 is N - 1,
    draw_scaled_grid(N1, CellH, CellW, Marks, Common_Pokemon_Pos, PlayerX, PlayerY,PokeCenterX,PokeCenterY).

% Draw horizontal divider like +---+---+...
draw_horizontal_line(0, _) :- write('+'), nl.
draw_horizontal_line(N, CellW) :-
    write('+'),
    draw_n_chars('-', CellW),
    N1 is N - 1,
    draw_horizontal_line(N1, CellW).

draw_n_chars(_, 0).
draw_n_chars(Char, N) :-
    N > 0,
    write(Char),
    N1 is N - 1,
    draw_n_chars(Char, N1).

% Draw cell row with CellH rows
draw_scaled_row(_, _, 0, _, _, _, _, _,_,_) :- !.
draw_scaled_row(Row, TotalCols, LineInCell, CellW, Marks, Common_Pokemon, PlayerX, PlayerY,PokeCenterX,PokeCenterY) :-
    draw_scaled_row_line(Row, 0, TotalCols, LineInCell, CellW, Marks, Common_Pokemon, PlayerX, PlayerY,PokeCenterX,PokeCenterY),
    L1 is LineInCell - 1,
    draw_scaled_row(Row, TotalCols, L1, CellW, Marks, Common_Pokemon, PlayerX, PlayerY,PokeCenterX,PokeCenterY).

% Draw one horizontal line of all cells
draw_scaled_row_line(_, Col, TotalCols, _, _, _, _, _, _, _, _) :-
    Col >= TotalCols, write('|'),nl.
draw_scaled_row_line(Row, Col, TotalCols, LineInCell, CellW, Marks, Common_Pokemon, PlayerX, PlayerY,PokeCenterX,PokeCenterY) :-
    write('|'),
    ( 
        LineInCell =:= 2, Col =:= PlayerX, Row =:= PlayerY ,
        write_centered('P', CellW)
    ;
        LineInCell =:= 2, member((Col, Row), Marks) ,
        write_centered('#', CellW)
    ;
        LineInCell =:= 2, member((Col, Row), Common_Pokemon) ,
        write_centered('C', CellW)
    ;
        LineInCell =:= 2, Col =:= PokeCenterX, Row =:= PokeCenterY ,
        write_centered('H', CellW)
    ;
        
        write_n_spaces(CellW)
    ),
    C1 is Col + 1,
    draw_scaled_row_line(Row, C1, TotalCols, LineInCell, CellW, Marks, Common_Pokemon, PlayerX, PlayerY,PokeCenterX,PokeCenterY).

% Print centered content like '#', padded with spaces
write_centered(Text, Width) :-
    atom_length(Text, TextLen),
    (TextLen > Width ->
        atom_chars(Text, Chars),
        length(Trimmed, Width),
        append(Trimmed, _, Chars),
        atom_chars(TrimmedText, Trimmed),
        write(TrimmedText)  % <- gunakan langsung, tidak perlu CenteredText
    ;
        PadLeft is (Width - TextLen) // 2,
        PadRight is Width - TextLen - PadLeft,
        write_n_spaces(PadLeft),
        write(Text),
        write_n_spaces(PadRight)
    ).

write_n_spaces(N) :-
    draw_n_chars(' ', N).
