% rumus.pl
% Berisi perhitungan damage, exp, naik level, dan efek evolusi


% data pokemon yang aktif
:- dynamic(species/2).          % species(PokemonID, Species)
:- dynamic(exp/2).              % exp(PokemonID, Amount)
:- dynamic(level/2).            % level(PokemonID, Level)
:- dynamic(stats/4).            % stats(PokemonID, HP, Atk, Def)
:- dynamic(skills/2).           % skills(ID, List_Skills)    


% RUMUS DAMAGE

% Damage = ((PowerSkill * ATK) / (DEF* 0.2)) * Modifier.
% damage_calculation(+PowerSkill, +ATK, +DEF, +SkillType, +TargetType, -Damage)
damage_calculation(PowerSkill, Atk, Def, SkillType, TargetType, Damage) :-
    get_effectiveness(SkillType, TargetType, Modifier),
    DefMod is Def * 0.2,
    BaseDamage is (PowerSkill * Atk) / DefMod,
    FinalDamage is BaseDamage * Modifier,
    Damage is round(FinalDamage).


% PERHITUNGAN EXP

% GainedExp = BaseExpGivenRarity + (Level * 2)
% exp_gain_calculation(+Rarity, +Level, -GainedExp )
exp_gain_calculation(Rarity, Level, GainedExp ) :-
    base_exp_given(Rarity, Base),
    GainedExp  is Base + Level * 2.

% NeededExp = BaseExpRarity * Level
% exp_level_up(+Rarity, +Level, -NeededExp)
exp_level_up(Rarity, Level, NeededExp) :-
    base_exp_up(Rarity, Base),
    NeededExp is Base * Level.


% LEVEL UP & EVOLUSI

% level_up(+ID)
level_up(ID) :-
    level(ID, L),
    NewL is L + 1,
    retract(level(ID, L)),
    assertz(level(ID, NewL)),

    stats(ID, HP, Atk, Def),
    NewHP is HP + 2,
    NewAtk is Atk + 1,
    NewDef is Def + 1,
    retract(stats(ID, HP, Atk, Def)),
    assertz(stats(ID, NewHP, NewAtk, NewDef)),

    update_skills(ID, NewL),
    check_special_level(ID, NewL).

% Update skill berdasarkan level
% update_skills(+ID, +Level)
update_skills(ID, Level) :-
    species(ID, Species),
    pokemon_data(Species, _, _, _, _, _, SkillsFull),
    filter_skills_by_level(Level, SkillsFull, FilteredSkills),
    retract(skills(ID, _)),
    assertz(skills(ID, FilteredSkills)).

% Cek efek khusus level (evolusi / skill baru)
% check_special_level(+ID, +Level) 
check_special_level(ID, 5) :-
    format('Level 5! Skill baru mungkin tersedia untuk ~w.~n', [ID]), 
    !.
check_special_level(ID, 10) :-
    evolution(ID),
    !.
check_special_level(_, _).

% Evolusi jika tersedia
% evolution(+ID)
evolution(ID) :-
    species(ID, OldSpecies),
    ( evolve_to(OldSpecies, NewSpecies) ->
        retract(species(ID, OldSpecies)),
        assertz(species(ID, NewSpecies)),
        
        pokemon_data(NewSpecies, _, _, NewHP, NewAtk, NewDef, NewSkills),
        retract(stats(ID, _, _, _)),
        assertz(stats(ID, NewHP, NewAtk, NewDef)),
        
        filter_skills_by_level(10, NewSkills, FinalSkills),
        retract(skills(ID, _)),
        assertz(skills(ID, FinalSkills)),

        format('~w berevolusi menjadi ~w!~n', [OldSpecies, NewSpecies])
    ; format('~w tidak memiliki bentuk evolusi.~n', [OldSpecies])
    ).


% DATA EXP

base_exp_given(common, 10).
base_exp_given(rare, 20).
base_exp_given(epic, 30).
base_exp_given(legendary, 40).

base_exp_up(common, 20).
base_exp_up(rare, 30).
base_exp_up(epic, 40).
base_exp_up(legendary, 50).


% DATA EVOLUSI

evolve_to(charmander, charmeleon).
evolve_to(squirtle, wartortle). 
