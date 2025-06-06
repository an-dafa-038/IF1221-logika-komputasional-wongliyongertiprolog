% bag.pl
:- dynamic(slot/2).              % slot(Index, Item)

% ========= %
% INIT TAS  %
% ========= %

initBag :-
    initSlots(1),
    assertz(playersPokemon([])),
    write('Tas berhasil diinisialisasi dengan 20 pokeball kosong.'), nl.

initSlots(41) :- !.
initSlots(N) :-
    (N =< 20 -> assertz(slot(N, pokeball(empty)))
    ; assertz(slot(N, empty))),
    N1 is N + 1,
    initSlots(N1).

% ============ %
% TAMPILAN TAS %
% ============ %

showBag :-
    nl,
    write('============================================================= ISI TAS ============================================================='), nl,
    draw_horizontal_line(5, 25),
    draw_scaled_bag(8, 5, 25),
    write('==================================================================================================================================='), nl, !.

% Gambar tas dalam bentuk grid
draw_scaled_bag(Rows, Cols, CellW) :-
    draw_bag_grid(Rows, Cols, CellW, 1).

draw_bag_grid(0, _, _, _) :- !.
draw_bag_grid(R, Cols, CellW, StartIndex) :-
    draw_bag_line(Cols, CellW, StartIndex),
    draw_horizontal_line(Cols, CellW),
    R1 is R - 1,
    NextIndex is StartIndex + Cols,
    draw_bag_grid(R1, Cols, CellW, NextIndex).

draw_bag_line(0, _, _) :- write('|'), nl.
draw_bag_line(Cols, CellW, Index) :-
    write('|'),
    ( slot(Index, pokeball(empty)) ->
        write_centered('Pokeball', CellW)
    ; slot(Index, pokeball(ID)) ->
    ( species(ID, Name), level(ID, Level) ->
        (
            is_in_party(ID) -> 
                format_species_display(Name, Level, '[In Party]', Display)
            ; format_species_display(Name, Level, '', Display)
        )
    ; Display = ID  % fallback kalau species nggak ketemu
    ),
    write_centered(Display, CellW)
    ; slot(Index, tools(Tool)) ->
        write_centered(Tool, CellW)
    ; 
        write_centered(' ', CellW)
    ),
    NextCol is Cols - 1,
    NextIndex is Index + 1,
    draw_bag_line(NextCol, CellW, NextIndex).


% =================== %
% OPERASI DASAR TAS   %
% =================== %

addItem(Item) :-
    find_empty_slot(N),
    retract(slot(N, empty)),
    assertz(slot(N, Item)),
    format('Item ~w berhasil ditambahkan ke slot ~d!~n', [Item, N]), !.

addItem(_) :-
    write('Tas penuh! Tidak ada slot kosong untuk menambahkan item.'), nl.

removeItem(N) :-
    between(1, 40, N),
    slot(N, Item),
    Item \= empty,
    retract(slot(N, Item)),
    assertz(slot(N, empty)),
    format('Item di slot ~d telah dihapus!~n', [N]), !.

removeItem(N) :-
    format('Slot ~d sudah kosong atau tidak valid.~n', [N]).

getSlot(N, Item) :-
    between(1, 40, N),
    slot(N, Item).

find_empty_slot(N) :-
    between(1, 40, N),
    slot(N, empty), !.

find_empty_pokeball(N) :-
    between(1, 40, N),
    slot(N, pokeball(empty)), !.

% Untuk menyimpan pokemon ke dalam pokeball
store_pokemon_to_bag(ID) :-
    is_in_party(ID),
    species(ID, Species),
    format('Pokemon ~w saat ini ada di party dan tidak dapat dimasukkan ke dalam tas.~n', [Species]), !.

store_pokemon_to_bag(ID) :-
    find_empty_pokeball(Slot),
    retract(slot(Slot, pokeball(empty))),
    assertz(slot(Slot, pokeball(ID))),
    playersPokemon(PList),
    retract(playersPokemon(PList)),
    assertz(playersPokemon([ID|PList])), !.

store_pokemon_to_bag(ID) :-
    format('Tidak ada slot kosong untuk menyimpan pokemon dengan ID ~w!~n', [ID]).


% Untuk display pokemon di dalam tas
format_species_display(Name, Level, Status, Display) :-
    % pastikan Level adalah atom
    ( atom(Level) -> LvlAtom = Level
    ; number(Level) -> number_codes(Level, Codes), atom_codes(LvlAtom, Codes)
    ; LvlAtom = '???'  % fallback buat nilai aneh
    ),
    atom_concat(Name, '(', Temp1),
    atom_concat(Temp1, LvlAtom, Temp2),
    atom_concat(Temp2, ')', BaseDisplay),
    ( Status \= '' -> atom_concat(BaseDisplay, ' ', Temp3), atom_concat(Temp3, Status, Display)
    ; Display = BaseDisplay).


% for debugging purpose only
showPlayersPokemon :-
    playersPokemon(List),
    write('Semua Pokemon milik pemain:'), nl,
    forall(member(ID, List),
        (species(ID, Name), level(ID, Level),
         format('- ~w (Lv. ~w)~n', [Name, Level])
        )
    ).

% Untuk mengecek apakah pokemon ada di party atau tidak
is_in_party(ID) :-
    party(_, ID), !.
