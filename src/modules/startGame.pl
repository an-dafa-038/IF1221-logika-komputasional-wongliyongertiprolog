% Rule untuk mereset state game
resetGame :-
    retractall(pemain(_, _, _, _)),
    retractall(slot(_, _)),
    retractall(party(_, _)),
    retractall(grassPos(_)),
    retractall(commonPokemonPos(_)),
    retractall(pokeCenter(_, _, _)).

startGame :-
    resetGame,
    input_pemain,
    initBag,
    initParty,
    set_pokemon_starter,
    initMap, !.