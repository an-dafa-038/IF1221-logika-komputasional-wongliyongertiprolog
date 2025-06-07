% status.pl
% Menangani efek status akibat skill seperti burn, paralyze, confuse, dll.

:- dynamic(status_effect/4).
% status_effect(ID, Effect, TurnLeft, ActionType)
:- dynamic(block/2).

% Helper: Ubah ID → Nama Spesies
id_to_name(ID, NameCap) :-
    species(ID, Species),
    atom_chars(Species, [H|T]),
    lower_upper(H, HCap),
    atom_chars(NameCap, [HCap|T]).

% Terapkan status efek ke Pokémon

apply_status(ID, _) :-
    species(ID, mewtwo), !, 
    id_to_name(ID, Name),
    format('~w kebal terhadap status efek apapun.~n', [Name]).

apply_status(ID, Effect) :-
    Effect \= none,
    effect_detail(Effect, _, Duration, Action),
    retractall(status_effect(ID, Effect, _, _)),
    assertz(status_effect(ID, Effect, Duration, Action)),
    id_to_name(ID, Name),
    ( Duration > 0,
    format('Efek ~w diterapkan pada ~w selama ~d turn.~n', [Effect, Name, Duration])
    ;
    format('Efek ~w diterapkan pada ~w. ~n', [Effect, Name])   
    ).

apply_status(_, none).

% Jalankan efek status tiap turn
tick_status_effects :-
    forall(status_effect(ID, Effect, TurnLeft, Action),
        (
            status_action(ID, Action, TurnLeft),
            NewTurn is TurnLeft - 1,
            retract(status_effect(ID, Effect, TurnLeft, Action)),
            (NewTurn > 0 ->
                assertz(status_effect(ID, Effect, NewTurn, Action))
            ;
                Effect \= weaken,
                id_to_name(ID, Name),
                format('Efek ~w pada ~w telah berakhir.~n', [Effect, Name])
            ;
                true
            )
        )
    ).

% Efek-efek status aktif
status_action(ID, hp_minus_3, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    NewHP is max(0, HP - 3),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    id_to_name(ID, Name),
    format('~w kehilangan 3 HP karena "Burn".~n', [Name]).

status_action(ID, hp_minus_5, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    NewHP is max(0, HP - 5),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    id_to_name(ID, Name),
    format('~w kehilangan 5 HP karena "Heavy Burn".~n', [Name]).

status_action(ID, atk_minus_3, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    NewAtk is max(0, Atk - 3),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, HP, NewAtk, Def)),
    id_to_name(ID, Name),
    format('ATK ~w menurun sebesar 3 poin karena efek skill "Bubble".~n', [Name]).

status_action(ID, fail_chance_20, TurnLeft) :-
    random(1, 6, N),
    (   N =:= 1,
        TurnLeft mod 2 =:= 0 ->
        assertz(block(ID,paralyze))
    ; true).

status_action(ID, skip_20, TurnLeft) :-
    random(1, 6, N),
    (   N =:= 1,
        TurnLeft mod 2 =:= 0 ->
        assertz(block(ID,confuse))
    ; true).

status_action(ID, tidur, TurnLeft):-
    (TurnLeft mod 2 =:= 0 ->
        assertz(block(ID,tidur))
    ; true).
    
status_action(_, none,_).

check_blocking_status(ID):-
    block(ID,Effect),
    id_to_name(ID, Name),
    (
        Effect = 'paralyze',
        format('~w lumpuh dan gagal bergerak!~n', [Name])
    ;
        Effect = 'confuse',
        format('~w bingung dan gagal bergerak!~n', [Name])
    ;
        Effect = 'tidur',
        format('sst... ~w sedang tidur nyenyak...~n', [Name])
    ),
    retractall(block(ID,_)).

apply_heal(ID) :-
    stats(ID, HP, Atk, Def),
    level(ID, Lvl),
    MaxHP is 35 + Lvl * 2,  % asumsi perhitungan MaxHP
    HealAmt is round(MaxHP * 0.4),
    NewHP is min(MaxHP, HP + HealAmt),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    id_to_name(ID, Name),
    format('~w pulih ~d HP dan tertidur selama 1 turn~n', [Name, HealAmt]),
    retractall(status_effect(ID, tidur,_,_)),
    assertz(status_effect(ID, tidur, 3, tidur)).