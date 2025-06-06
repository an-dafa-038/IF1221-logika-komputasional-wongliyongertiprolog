% status.pl
% Menangani efek status akibat skill seperti burn, paralyze, confuse, dll.

:- dynamic(status_effect/4).
% status_effect(ID, Effect, TurnLeft, ActionType)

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
    retractall(status_effect(ID, _, _, _)),
    assertz(status_effect(ID, Effect, Duration, Action)),
    id_to_name(ID, Name),
    format('Efek ~w diterapkan pada ~w selama ~d turn.~n', [Effect, Name, Duration]).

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
                id_to_name(ID, Name),
                format('Efek ~w pada ~w telah berakhir.~n', [Effect, Name])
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
    format('~w kehilangan 3 HP karena burn.~n', [Name]).

status_action(ID, hp_minus_5, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    NewHP is max(0, HP - 5),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    id_to_name(ID, Name),
    format('~w kehilangan 5 HP karena burn parah.~n', [Name]).

status_action(ID, atk_minus_3, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    NewAtk is max(0, Atk - 3),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, HP, NewAtk, Def)),
    id_to_name(ID, Name),
    format('ATK ~w menurun sebesar 3 poin karena efek skill.~n', [Name]).

status_action(ID, fail_chance_20, TurnLeft) :-
    random(1, 6, N),
    id_to_name(ID, Name),
    (   N =:= 1,
        TurnLeft mod 2 =\= 0 ->
        format('~w gagal menyerang karena paralyze!~n', [Name]), fail
    ; true).

status_action(ID, skip_20, _TurnLeft) :-
    random(1, 6, N),
    id_to_name(ID, Name),
    (N =:= 1 ->
        format('~w bingung dan gagal bergerak!~n', [Name]), fail
    ; true).

status_action(ID, heal, _TurnLeft) :-
    stats(ID, HP, Atk, Def),
    level(ID, Lvl),
    MaxHP is 35 + Lvl * 2,  % asumsi perhitungan MaxHP
    HealAmt is round(MaxHP * 0.4),
    NewHP is min(MaxHP, HP + HealAmt),
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, Atk, Def)),
    id_to_name(ID, Name),
    format('~w pulih ~d HP dan tertidur selama 1 turn~n', [Name, HealAmt]).

status_action(ID, tidur, _TurnLeft):-
    id_to_name(ID, Name),
    format('sst... ~w sedang tidur nyenyak...~n', [Name]), fail.
    
status_action(_, none).
