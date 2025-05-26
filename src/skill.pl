% skill.pl
% Fakta dan rule terkait skill dan efek dalam permainan

:- module(skill, [
    skill/5,
    effect_detail/4,
    effectiveness/3,
    get_effectiveness/3,
    get_skill_info/5
]).

% skill(Nama, Type, Power, Effect, Cooldown)

skill(tackle, normal, 35, none, 0).
skill(scratch, normal, 35, none, 0).
skill(ember, fire, 40, burn, 0).
skill(fire_spin, fire, 35, burn5, 2).
skill(water_gun, water, 40, none, 0).
skill(bubble, water, 30, lower_atk, 0).
skill(thunder_shock, electric, 40, paralyze, 0).
skill(quick_attack, normal, 30, none, 0).
skill(rock_throw, rock, 50, none, 0).
skill(gust, flying, 30, none, 0).
skill(rest, normal, 0, heal, 0).
skill(ice_shard, ice, 40, none, 0).
skill(psychic_blast, psychic, 25, confuse, 0).
skill(mind_shock, psychic, 20, area_damage, 2).


% effect_detail(EffectName, Description, Duration, ActionType)

effect_detail(none, '-', 0, none).
effect_detail(burn, 'Target kehilangan 3 HP/turn selama 2 turn', 2, hp_minus_3).
effect_detail(burn5, 'Target kehilangan 5 HP/turn selama 2 turn', 2, hp_minus_5).
effect_detail(lower_atk, 'Turunkan ATK lawan sebesar 3 (permanent)', 0, atk_minus_3).
effect_detail(paralyze, '20% gagal menyerang setiap turn', 3, fail_chance_20).
effect_detail(heal, 'Pulihkan 40% HP', 0, heal).
effect_detail(area_damage, 'Serang semua Pokémon lawan', 0, aoe).
effect_detail(confuse, '20% musuh skip turn', 1, skip_20).


% effectiveness(TypeAttack, TypeTarget, Multiplier)

effectiveness(fire, ice, 1.5).
effectiveness(fire, water, 0.5).
effectiveness(fire, fire, 0.5).
effectiveness(fire, rock, 0.5).
effectiveness(water, fire, 1.5).
effectiveness(water, rock, 1.5).
effectiveness(water, electric, 0.5).
effectiveness(water, water, 0.5).
effectiveness(electric, water, 1.5).
effectiveness(electric, flying, 1.5).
effectiveness(electric, rock, 0.5).
effectiveness(electric, electric, 0.5).
effectiveness(flying, electric, 0.5).
effectiveness(flying, rock, 0.5).
effectiveness(flying, ice, 0.5).
effectiveness(rock, fire, 1.5).
effectiveness(rock, flying, 1.5).
effectiveness(rock, ice, 1.5).
effectiveness(rock, water, 0.5).
effectiveness(rock, rock, 0.5).
effectiveness(ice, flying, 1.5).
effectiveness(ice, fire, 0.5).
effectiveness(ice, rock, 0.5).
effectiveness(ice, water, 0.5).
effectiveness(normal, rock, 0.5).
effectiveness(_, _, 1).  % basis


% get_effectiveness(AtkType, DefType, Multiplier)

get_effectiveness(AtkType, DefType, Multiplier) :-
    effectiveness(AtkType, DefType, Multiplier), !.
get_effectiveness(_, _, 1). % basis


% get_skill_info(Name, Type, Power, Effect, Cooldown)

get_skill_info(Name, Type, Power, Effect, Cooldown) :-
    skill(Name, Type, Power, Effect, Cooldown).
