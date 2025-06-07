% itemDrop.pl
% Untuk fitur bonus: Item Drop

% Generate chance item drop
try_item_drop :-
    random(0, 100, Chance),
    (
        Chance =< 75,
        drop_item
    ;
        true
    ).

% Pilih item berdasarkan probabilitas
drop_item :-
    random(0, 100, Rate),
    choose_item(Rate, Item),
    item_display(Item, Display),
    format('~nItem ditemukan: ~w~n', [Display]),
    addItem(Item).

% Item yang didapat berdasarkan Rate
choose_item(Rate, pokeball(empty)) :- Rate =< 50, !.
choose_item(Rate, potion) :- Rate =< 80, !.
choose_item(Rate, super_potion) :- Rate =< 95, !.
choose_item(Rate, hyper_potion) :- Rate > 95.

% Untuk display item di tas dan output
item_display(pokeball(empty), 'Pokeball').
item_display(potion, 'Potion').
item_display(super_potion, 'Super Potion').
item_display(hyper_potion, 'Hyper Potion').


