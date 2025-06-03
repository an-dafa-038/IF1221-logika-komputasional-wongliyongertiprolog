% bag.pl
% Fakta dan rule terkait Tas 

:- dynamic(slot/2).
:- dynamic(initBag/0).


% ======== %
% INIT BAG %
% ======== %

% Inisialisasi tas: 40 slot, 20 diisi pokeball kosong
initBag :-
    \+ slot(_, _),
    initSlots(1),
    write('Tas berhasil diinisialisasi dengan 20 pokeball kosong.'), nl.

% Mengisi slot 1-20 dengan pokeball kosong, sisanya kosong
initSlots(41) :- !. % Selesai di slot ke 41
initSlots(N) :-
    (N =< 20 -> assertz(slot(N, pokeball(empty)))
    ; assertz(slot(N, empty))),
    N1 is N + 1,
    initSlots(N1).


% ============ %
% TAMPILAN TAS %
% ============ %

% Menampilkan tas dalam bentuk tabel
showBag :-
    write('============================ Isi Tas ============================='), nl,
    Cols = 5,
    Rows = 8,
    CellW = 12, 
    showBagRows(1, Cols, Rows, CellW),
    draw_horizontal_line(Cols, CellW),
    write('=================================================================='), nl, !.

showBagRows(N, _, _, _) :-
    N > 40, !.
showBagRows(N, Cols, Rows, CellW) :-
    draw_horizontal_line(Cols, CellW),
    draw_row(N, Cols, CellW),
    N1 is N + Cols,
    showBagRows(N1, Cols, Rows, CellW).


draw_row(Start, Cols, CellW) :-
    write('|'),
    draw_cells(Start, Cols, CellW),
    nl.

draw_cells(_, 0, _) :- !.
draw_cells(N, Cols, CellW) :-
    (slot(N, Item) -> format_cell(Item, Cell)
    ; Cell = ' '),
    write(' '), write(Cell),
    pad_right(Cell, CellW - 1),
    write('|'),
    N1 is N + 1,
    Cols1 is Cols - 1,
    draw_cells(N1, Cols1, CellW).

% Format item agar lebih ringkas
format_cell(pokeball(filled), 'Pokeball*').
format_cell(pokeball(empty), 'Pokeball').
format_cell(tools(Name), ToolLabel) :-
    atom_concat('Tool:', Name, ToolLabel).
format_cell(empty, 'Empty').
format_cell(_, '?').


% Mengisi sisa spasi setelah isi cell agar tampak rapi 
pad_right(Text, Width) :-
    atom_length(Text, Len),
    Spaces is max(0, Width - Len),
    draw_n_chars(' ', Spaces).


% ==================== %
% OPERASI TAS TAMBAHAM %
% ==================== %

% Tambah item ke slot empty
addItem(Item) :-
    find_empty_slot(N),
    retract(slot(N, empty)),
    assertz(slot(N, Item)),
    format('Item ~w berhasil ditambahkan ke slot ~d!~n', [Item, N]), !.

addItem(_) :-
    write('Tas penuh! Tidak ada slot kosong untuk menambahkan item.'), nl.

% Menghapus item di slot tertentu
removeItem(N) :-                  % N untuk slot kosong
    between(1, 40, N),
    retract(slot(N, _)),
    assertz(slot(N, empty)),
    format('Item di slot ~d telah dihapus!~n', [N]).

% Ambil item di slot tertentu
getSlot(N, Item) :-
    between(1, 40, N),
    slot(N, Item).

% Cari slot kosong pertama
find_empty_slot(N) :-
    between(1, 40, N),
    slot(N, empty), !.

% Untuk mencari slot pokeball kosong
find_empty_pokeball(N) :-
    between(1, 40, N),
    slot(N, pokeball(empty)), !.