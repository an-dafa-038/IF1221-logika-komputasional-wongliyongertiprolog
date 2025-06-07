% Rule untuk mereset state game
resetGame :-
    (
        phase(_),
        initMainMenu
    ;
        \+ phase(_)
    ),
    retractall(pemain(_, _, _, _)),
    retractall(slot(_, _)),
    retractall(party(_, _)),
    retractall(grassPos(_)),
    retractall(commonPokemonPos(_)),
    retractall(phase(_)),
    retractall(pokeCenter(_, _, _)), !.

startGame :-
    resetGame,
    input_pemain,
    initBag,
    initParty,
    set_pokemon_starter,
    initMap, assertz(phase(exploring)), !.