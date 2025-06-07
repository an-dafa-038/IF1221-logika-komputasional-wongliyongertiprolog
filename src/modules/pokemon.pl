% pokemon.pl
% fakta dan rule terkait pokemon

:- dynamic(player_party/1).     % player_party([ListOfPokemon])
:- dynamic(id_counter/1).       % id_counter(N) : counter untuk generate ID
:- dynamic(playersPokemon/1).   % playersPokemon([ListOfPlayersPokemon]) List  ID pokemon yang dimiliki player (party dan bag)
% data pokemon yang aktif
:- dynamic(species/2).          % species(PokemonID, Species)
:- dynamic(exp/2).              % exp(PokemonID, Amount)
:- dynamic(level/2).            % level(PokemonID, Level)
:- dynamic(stats/4).            % stats(PokemonID, HP, Atk, Def)
:- dynamic(skills/2).           % skills(ID, List_Skills)
:- dynamic(rarity/2).
:- dynamic(type/2).         

% Data dasar tiap pokemon: species, rarity, type, HP, Attack, Defense, list skill (skill(LevelRequired, SkillName))
pokemon_data(charmander, common, fire, 35, 15, 10, [skill(1,scratch), skill(5,ember)]).
pokemon_data(squirtle, common, water, 40, 12, 15, [skill(1,tackle), skill(5,water_gun)]).
pokemon_data(pidgey, common, flying, 30, 14, 10, [skill(1,tackle), skill(5,gust)]).
pokemon_data(charmeleon, common, fire, 35, 15, 10, [skill(10,ember), skill(10,fire_spin)]).
pokemon_data(wartortle, common, water, 40, 12, 15, [skill(10,water_gun), skill(10,bubble)]).
pokemon_data(pikachu, rare, electric, 30, 16, 10, [skill(1,thunderShock), skill(5,quickAttack)]).
pokemon_data(geodude, rare, rock, 30, 20, 25, [skill(1,tackle), skill(5,rockThrow)]).
pokemon_data(snorlax, epic, normal, 70, 30, 20, [skill(1,tackle), skill(5,rest)]).
pokemon_data(articuno, legendary, ice, 60, 28, 35, [skill(1,gust), skill(5,iceShard)]).
pokemon_data(mewtwo, legendary, psychic, 250, 300, 250, [skill(1,psychic_blast), skill(1,mind_shock)]).

% List starter pokemon yang bisa dipilih random
pokemon_starter_list([charmander, squirtle, pidgey]).

% Counter untuk generate unique ID setiap pokemon baru dibuat
id_counter(1).

% Pilih 2 starter pokemon random dari pokemon_starter_list tanpa duplikat
generate_random_starter(S1, S2) :-
    pokemon_starter_list(List),
    random(0, 3, Index1),           % Pilih index pertama 0..2
    nth0(Index1, List, S1),         % Ambil pokemon di index pertama
    remove_index(Index1, List, List1), % Hapus pokemon pertama dari list
    random(0, 2, Index2),           % Pilih index kedua 0..1
    nth0(Index2, List1, S2).        % Ambil pokemon kedua

% Hapus elemen ke-N dari list
remove_index(0, [_|T], T).
remove_index(N, [H|T], [H|R]) :-
    N > 0,
    N1 is N - 1,
    remove_index(N1, T, R).

% Generate ID unik dan update counter
generate_id(ID) :-
    id_counter(N),
    ID is N,
    N1 is N + 1,
    retract(id_counter(N)),
    assertz(id_counter(N1)).

% Buat data pokemon starter: simpan level, species, exp, stats, dan skills sesuai level 1
create_pokemon_starter(Species, ID) :-
    pokemon_data(Species, Rarity, Type, HP, Atk, Def, Skills_Data),
    Level = 1,
    filter_skills_by_level(Level, Skills_Data, Skills),  % Filter skill yang bisa dipakai di level ini
    assertz(level(ID, Level)),
    assertz(species(ID, Species)),
    assertz(exp(ID, 0)),
    assertz(stats(ID, HP, Atk, Def)),
    assertz(type(ID,Type)),
    assertz(rarity(ID,Rarity)),
    assertz(skills(ID, Skills)).

% Filter skill sesuai level pokemon, hanya skill dengan Req_Level =< Level yang masuk
filter_skills_by_level(_, [], []).
filter_skills_by_level(Level, [skill(Req_Level, Skill)|T], [Skill|Filtered]) :-
    Req_Level =< Level,
    filter_skills_by_level(Level, T, Filtered).
filter_skills_by_level(Level, [skill(Req_Level, _)|T], Filtered) :-
    Req_Level > Level,
    filter_skills_by_level(Level, T, Filtered).

% Set pokemon starter pemain: generate 2 pokemon, buat ID dan data lengkap, simpan di party pemain
set_pokemon_starter :-
    generate_random_starter(Species1, Species2),
    generate_id(ID1),
    generate_id(ID2),
    create_pokemon_starter(Species1, ID1),
    create_pokemon_starter(Species2, ID2),
    assertz(player_party([ID1, ID2])), % Simpan list ID pokemon ke party pemain
    format('Kamu mendapatkan ~w dan ~w sebagai starter!~n', [Species1, Species2]),
    handle_new_pokemon(ID1),
    handle_new_pokemon(ID2).

% Untuk menangani pokemon baru supaya dimasukkan secara otomatis ke party atau tas
handle_new_pokemon(ID) :-
    store_pokemon_to_bag(ID),
    (
        \+ party(_,none),
        id_to_name(ID, Name),
        format('~w telah dimasukkan kedalam tas!', [Name])
    ;
        add_to_party(ID)
    ).