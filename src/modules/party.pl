% party.pl
% Berisi rule dan facts terkait party

% Dynamic facts
:- dynamic(party/2). % party(Index, id pokemon)


% ========== %
% INIT PARTY %
% ========== %

initParty :-
    forall(between(0, 3, I), assertz(party(I, none))).

% Jika party index > 3, stop
fill_party_from_bag(PartyIdx, _) :-
    PartyIdx > 3, !.

% Jika slot > 40, stop
fill_party_from_bag(_, SlotIdx) :-
    SlotIdx > 40, !.

% Jika ditemukan pokeball berisi pokemon, masukkan ke party
fill_party_from_bag(PartyIdx, SlotIdx) :-
    slot(SlotIdx, pokeball(filled(ID))),
    ID \= empty,
    assertz(party(PartyIdx, ID)),
    NextPartyIdx is PartyIdx + 1,
    NextSlotIdx is SlotIdx + 1,
    fill_party_from_bag(NextPartyIdx, NextSlotIdx), !.

% Jika bukan pokeball isi pokemon, lanjut ke slot berikutnya
fill_party_from_bag(PartyIdx, SlotIdx) :-
    NextSlotIdx is SlotIdx + 1,
    fill_party_from_bag(PartyIdx, NextSlotIdx).


% ========= %
% ADD PARTY %
% ========= %

% Menambahkan pokemon ke party jika ada slot kosong
add_to_party(ID) :-
    between(0, 3, Index),
    party(Index, none), !, % ambil slot kosong pertama, lalu stop
    retract(party(Index, none)),
    assertz(party(Index, ID)),
    species(ID, Name),
    format('~w telah dimasukkan ke party pada slot ~d.~n', [Name, Index]), !.


% ========= %
% SET PARTY %
% ========= %

% Untuk menukar pokemon pada party
setParty(PartyIdx, BagIdx) :-
    (PartyIdx < 0 ; PartyIdx > 3 ; \+ between(1, 40, BagIdx)) ->
        write('Gagal menukar! pastikan indeks valid.'), nl, !, fail
    ;

    % Pastikan terdapat pokemon pada tas dan party yang hendak ditukar
    party(PartyIdx, PartyPoke),
    slot(BagIdx, pokeball(ID)),

    % Jangan tukar kalau ID di party = ID di bag
    (PartyPoke == ID ->
        write('Gagal menukar! Pokemon yang sama.'), nl, !, fail
    ; true),

    % Jangan tukar kalau ID dari bag sudah ada di party
    (party(_, ID) ->
        write('Gagal menukar! Pokemon dari bag sudah ada di party.'), nl, !, fail
    ; true),

    % Tukar isinya
    retract(party(PartyIdx, PartyPoke)),
    assertz(party(PartyIdx, ID)),

    species(PartyPoke, PartyName),
    species(ID, BagPoke),

    format('Pemain menukar ~w di party dengan ~w di bag.~n', [PartyName, BagPoke]),
    write('Pokemon yang ada di party saat ini:'), nl,
    showParty, !.

setParty(_, _) :-
    write('Gagal menukar! pastikan indeks valid dan slot mengandung pokemon.'), nl.


% ========== %
% SHOW PARTY %
% ========== %

% Menampilkan isi party
showParty :-
    ( \+ party(_, _) ->
        write('Party kosong.'), nl
    ;
    forall(between(0, 3, Index),
        (
            party(Index, ID), 
            ID \= none, 
            id_to_name(ID,Name), 
            type(ID,Type),
            level(ID, Level),
            stats(ID,HP,_,_),
            base_stats(ID,MaxHP,_,_) ->
                Index1 is Index + 1,
                format('~d. ~w (Lv. ~d) | Tipe: ~w | HP: ~d/~d~n', [Index1, Name, Level, Type, HP, MaxHP])
        ; true))
    ).

% Untuk mengecek apakah pokemon ada di party atau tidak
is_in_party(ID) :-
    party(_, ID), !.
