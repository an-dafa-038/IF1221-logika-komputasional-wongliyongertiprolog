% party.pl
% Berisi rule dan facts terkait party

% Dynamic facts
:- dynamic(party/2). % party(Index, Pokemon)


% ========== %
% INIT PARTY %
% ========== %

initParty :-
    fill_party_from_bag(0, 1). % Mulai dari party index 0 dan slot 1

% Jika party index > 3, stop
fill_party_from_bag(PartyIdx, _) :-
    PartyIdx > 3, !.

% Jika slot > 40, stop
fill_party_from_bag(_, SlotIdx) :-
    SlotIdx > 40, !.

% Jika ditemukan pokeball berisi pokemon, masukkan ke party
fill_party_from_bag(PartyIdx, SlotIdx) :-
    slot(SlotIdx, pokeball(filled(ID))),
    \+ ID = empty,
    assertz(party(PartyIdx, ID)),
    NextPartyIdx is PartyIdx + 1,
    NextSlotIdx is SlotIdx + 1,
    fill_party_from_bag(NextPartyIdx, NextSlotIdx), !.

% Jika bukan pokeball isi pokemon, lanjut ke slot berikutnya
fill_party_from_bag(PartyIdx, SlotIdx) :-
    NextSlotIdx is SlotIdx + 1,
    fill_party_from_bag(PartyIdx, NextSlotIdx).


% ========= %
% SET PARTY %
% ========= %

% Untuk menukar pokemon pada party
setParty(PartyIdx, BagIdx) :-
    PartyIdx >= 0, PartyIdx =< 3,
    between(1, 40, BagIdx),

    % Pastikan terdapat pokemon pada tas dan party yang hendak ditukar
    party(PartyIdx, PartyPoke),
    slot(BagIdx, pokeball(filled(ID))),

    % Tukar isinya
    retract(party(PartyIdx, PartyPoke)),
    assertz(party(PartyIdx, ID)),
    retract(slot(BagIdx, pokeball(filled(ID)))),
    assertz(slot(BagIdx, pokeball(filled(PartyPoke)))),

    format('Pemain menukar ~w di party dengan ~w di bag.~n', [PartyPoke, BagPoke]),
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
        (party(Index, ID), species(ID, Pokemon) ->
            Index1 is Index + 1,
            format('~d. ~w~n', [Index1, Pokemon])
        ; true))
    ).
