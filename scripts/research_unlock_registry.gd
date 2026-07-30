class_name ResearchUnlockRegistry
extends RefCounted

const VIEW_UNLOCKS: Dictionary = {
	"kinship_self": ["tech_bloodline_mapping"],
	"kinship_selected": ["tech_pairing_calculation"],
	"own_inbreeding": ["tech_bloodline_mapping"],
	"own_consciousness": ["tech_self_inscription"],
	"all_consciousness": ["tech_consciousness_negotiation"],
	"fitness": ["tech_genetic_diffusion"],
	"resource": ["tech_resource_internalization"],
	"health": ["tech_body_maintenance"],
	"fertility": ["tech_developmental_shaping"],
	"strategy_plane": ["tech_genetic_direction_control"],
}

const VIEW_LOCK_HINTS: Dictionary = {
	"kinship_self": "Need not yet arisen, or incomplete tech: Bloodline Mapping",
	"kinship_selected": "Need not yet arisen, or incomplete tech: Pairing Calculation",
	"own_inbreeding": "Need not yet arisen, or incomplete tech: Bloodline Mapping",
	"own_consciousness": "Need not yet arisen, or incomplete tech: Self-Inscription",
	"all_consciousness": "Need not yet arisen, or incomplete tech: Consciousness Negotiation",
	"fitness": "Need not yet arisen, or incomplete tech: Genetic Diffusion",
	"resource": "Need not yet arisen, or incomplete tech: Resource Internalization",
	"health": "Need not yet arisen, or incomplete tech: Body Maintenance",
	"fertility": "Need not yet arisen, or incomplete tech: Developmental Shaping",
	"strategy_plane": "Need not yet arisen, or incomplete tech: Genetic Direction Control",
}

## What each view is for once unlocked (numbers appear on cards / graph only after opening).
const VIEW_USE_HINTS: Dictionary = {
	"health": "Opens health on cards.",
	"fertility": "Opens fertility on cards.",
	"resource": "Opens resources on cards.",
	"kinship_self": "Opens kinship R to you on cards.",
	"kinship_selected": "Opens kinship R to the current selection.",
	"own_inbreeding": "Opens inbreeding F on cards.",
	"fitness": "Opens fitness.",
	"strategy_plane": "Opens heritable strategy tendencies.",
	"own_consciousness": "Marks bodies controlled by your consciousness.",
	"all_consciousness": "Opens consciousness faction distribution on the field.",
}

## View button labels (shared semantics for desk / kinship graph).
const VIEW_LABELS: Dictionary = {
	"health": "Health",
	"fertility": "Fertility",
	"resource": "Resources",
	"kinship_self": "Kinship to Me",
	"kinship_selected": "Kinship to Selected",
	"own_inbreeding": "Own Inbreeding",
	"fitness": "Fitness",
	"strategy_plane": "Strategy Plane",
	"own_consciousness": "My Consciousness",
	"all_consciousness": "Consciousness Factions",
}

## Approximate view button order as the tree advances; each view still gated by its tech prerequisite.
const VIEW_ORDER_EARLY_TO_LATE: Array[String] = [
	"health",
	"fertility",
	"resource",
	"kinship_self",
	"own_inbreeding",
	"kinship_selected",
	"fitness",
	"strategy_plane",
	"own_consciousness",
	"all_consciousness",
]

## Tech tree edges (authoritative structure: Growth / Reproduction / Consciousness paths + cross-links).
## Unlocks follow these prerequisite arrows only—not opening-campaign beat order or early/mid/late narrative tiers.
## TECHNOLOGY_ERA is desk layout columns only, not tech logic.
const TECHNOLOGY_EDGES: Array[Array] = [
	["tech_bloodline_mapping", "tech_pairing_calculation"],
	["tech_pairing_calculation", "tech_embryo_craft"],
	["tech_embryo_craft", "tech_gamete_engineering"],
	["tech_embryo_craft", "tech_external_gestation"],
	["tech_gamete_engineering", "tech_genetic_direction_control"],
	["tech_gamete_engineering", "tech_parental_recombination"],
	["tech_genetic_direction_control", "tech_genetic_diffusion"],
	["tech_parental_recombination", "tech_genetic_diffusion"],
	["tech_genetic_diffusion", "tech_lineage_maintenance"],
	["tech_body_maintenance", "tech_metabolic_scheduling"],
	["tech_body_maintenance", "tech_tissue_repair"],
	["tech_body_maintenance", "tech_developmental_shaping"],
	["tech_metabolic_scheduling", "tech_resource_internalization"],
	["tech_metabolic_scheduling", "tech_environmental_adaptation"],
	["tech_developmental_shaping", "tech_environmental_adaptation"],
	["tech_tissue_repair", "tech_aging_control"],
	["tech_aging_control", "tech_body_part_engineering"],
	["tech_body_part_engineering", "tech_carrier_engineering"],
	["tech_neural_interface", "tech_self_inscription"],
	["tech_personality_computation", "tech_self_inscription"],
	["tech_self_inscription", "tech_consciousness_copy"],
	["tech_self_inscription", "tech_consciousness_migration"],
	["tech_consciousness_copy", "tech_consciousness_negotiation"],
	["tech_consciousness_migration", "tech_consciousness_negotiation"],
	["tech_consciousness_negotiation", "tech_group_mind"],
	["tech_personality_computation", "tech_pairing_calculation"],
	["tech_environmental_adaptation", "tech_embryo_craft"],
	["tech_tissue_repair", "tech_neural_interface"],
	["tech_external_gestation", "tech_body_part_engineering"],
	["tech_carrier_engineering", "tech_consciousness_migration"],
	["tech_group_mind", "tech_lineage_maintenance"],
]

## Lane each node belongs to (Growth / Reproduction / Consciousness). Cross-links still follow TECHNOLOGY_EDGES.
const TECHNOLOGY_LANE: Dictionary = {
	"tech_bloodline_mapping": "Reproduction", "tech_pairing_calculation": "Reproduction", "tech_embryo_craft": "Reproduction",
	"tech_gamete_engineering": "Reproduction", "tech_external_gestation": "Reproduction",
	"tech_genetic_direction_control": "Reproduction", "tech_parental_recombination": "Reproduction",
	"tech_genetic_diffusion": "Reproduction", "tech_lineage_maintenance": "Reproduction",
	"tech_body_maintenance": "Growth", "tech_metabolic_scheduling": "Growth", "tech_tissue_repair": "Growth",
	"tech_developmental_shaping": "Growth", "tech_resource_internalization": "Growth", "tech_aging_control": "Growth",
	"tech_environmental_adaptation": "Growth", "tech_body_part_engineering": "Growth", "tech_carrier_engineering": "Growth",
	"tech_personality_computation": "Consciousness", "tech_neural_interface": "Consciousness", "tech_self_inscription": "Consciousness",
	"tech_consciousness_copy": "Consciousness", "tech_consciousness_migration": "Consciousness",
	"tech_consciousness_negotiation": "Consciousness", "tech_group_mind": "Consciousness",
}

## Approximate column position for desk layout only (0/1/2)—not unlock conditions or campaign early/mid/late.
const TECHNOLOGY_ERA: Dictionary = {
	# 0 left column, 1 middle, 2 right (layout)
	"tech_bloodline_mapping": 0, "tech_pairing_calculation": 0,
	"tech_body_maintenance": 0, "tech_metabolic_scheduling": 0, "tech_tissue_repair": 0,
	"tech_developmental_shaping": 0, "tech_personality_computation": 0, "tech_neural_interface": 0,
	"tech_embryo_craft": 1, "tech_gamete_engineering": 1, "tech_external_gestation": 1,
	"tech_resource_internalization": 1, "tech_aging_control": 1, "tech_environmental_adaptation": 1,
	"tech_self_inscription": 1, "tech_consciousness_copy": 1, "tech_consciousness_migration": 1,
	"tech_genetic_direction_control": 2, "tech_parental_recombination": 2, "tech_genetic_diffusion": 2,
	"tech_lineage_maintenance": 2, "tech_body_part_engineering": 2, "tech_carrier_engineering": 2,
	"tech_consciousness_negotiation": 2, "tech_group_mind": 2,
}

const ERA_NAMES: Array[String] = ["Origin", "Expansion", "Deep Tier"]
const LANE_ORDER: Array[String] = ["Growth", "Reproduction", "Consciousness"]

const TECHNOLOGY_NAMES: Dictionary = {
	"tech_bloodline_mapping": "Bloodline Mapping",
	"tech_pairing_calculation": "Pairing Calculation",
	"tech_embryo_craft": "Embryo Craft",
	"tech_gamete_engineering": "Gamete Engineering",
	"tech_external_gestation": "External Gestation",
	"tech_genetic_direction_control": "Genetic Direction Control",
	"tech_parental_recombination": "Parental Recombination",
	"tech_genetic_diffusion": "Genetic Diffusion",
	"tech_lineage_maintenance": "Lineage Maintenance",
	"tech_body_maintenance": "Body Maintenance",
	"tech_metabolic_scheduling": "Metabolic Scheduling",
	"tech_tissue_repair": "Tissue Repair",
	"tech_developmental_shaping": "Developmental Shaping",
	"tech_resource_internalization": "Resource Internalization",
	"tech_aging_control": "Aging Control",
	"tech_environmental_adaptation": "Environmental Adaptation",
	"tech_body_part_engineering": "Body Part Engineering",
	"tech_carrier_engineering": "Carrier Engineering",
	"tech_personality_computation": "Personality Computation",
	"tech_neural_interface": "Neural Interface",
	"tech_self_inscription": "Self-Inscription",
	"tech_consciousness_copy": "Consciousness Copy",
	"tech_consciousness_migration": "Consciousness Migration",
	"tech_consciousness_negotiation": "Consciousness Negotiation",
	"tech_group_mind": "Group Mind",
}

const RESEARCH_REQUIRED_CYCLES := 7

const TECHNOLOGY_RESEARCH_PERIOD_COSTS: Dictionary = {
	"tech_body_maintenance": 0.0,
	"tech_personality_computation": 8.0,
	"tech_bloodline_mapping": 12.0,
	"tech_metabolic_scheduling": 14.0,
	"tech_tissue_repair": 16.0,
	"tech_developmental_shaping": 18.0,
	"tech_pairing_calculation": 24.0,
	"tech_neural_interface": 32.0,
	"tech_resource_internalization": 34.0,
	"tech_environmental_adaptation": 36.0,
	"tech_aging_control": 44.0,
	"tech_embryo_craft": 52.0,
	"tech_gamete_engineering": 64.0,
	"tech_external_gestation": 68.0,
	"tech_self_inscription": 76.0,
	"tech_genetic_direction_control": 88.0,
	"tech_parental_recombination": 92.0,
	"tech_body_part_engineering": 104.0,
	"tech_carrier_engineering": 118.0,
	"tech_genetic_diffusion": 126.0,
	"tech_consciousness_copy": 150.0,
	"tech_consciousness_migration": 170.0,
	"tech_consciousness_negotiation": 205.0,
	"tech_lineage_maintenance": 220.0,
	"tech_group_mind": 260.0,
}

const TECHNOLOGY_EFFECT_DESCRIPTIONS: Dictionary = {
	"tech_body_maintenance": "Unlocks health display; health loss ×0.5, annual death rate ×0.5",
	"tech_personality_computation": "Current: conditional node (no formula change yet)",
	"tech_bloodline_mapping": "Unlocks kinship / inbreeding display",
	"tech_metabolic_scheduling": "Environmental income ×2, accumulated resources ×2, rest ×2, upkeep cost ×0.5",
	"tech_tissue_repair": "Treatment cost ×0.5, treatment recovery ×2; low-health death rate ×0.5",
	"tech_developmental_shaping": "Unlocks fertility display; newborn constitution floor greatly raised",
	"tech_pairing_calculation": "Unlocks kinship to selected individual; reproduction success ×2",
	"tech_neural_interface": "Consciousness copy / migration resource cost ×0.5",
	"tech_resource_internalization": "Unlocks resource display; environmental income ×2, accumulation ×2, upkeep ×0.5",
	"tech_environmental_adaptation": "Environmental income ×2; outsider acceptance cost ×0.5",
	"tech_aging_control": "Death rate above age 45 ×0.5; health loss again ×0.5",
	"tech_embryo_craft": "Reproduction cost ×0.5; reproduction success ×2; newborn floor raised",
	"tech_gamete_engineering": "Inbreeding penalty ×0.5; inbreeding crisis probability ×0.5",
	"tech_external_gestation": "Reproduction cost again ×0.5; success ×2; fertile age cap to 62",
	"tech_self_inscription": "Unlocks My Consciousness display",
	"tech_genetic_direction_control": "Unlocks strategy plane; strategy mutation ×0.5; inbreeding penalty again ×0.5",
	"tech_parental_recombination": "When shareholding genes enabled, strategy mutation again ×0.5",
	"tech_body_part_engineering": "Treatment recovery ×2; low-health death rate ×0.5",
	"tech_carrier_engineering": "Consciousness migration cost ×0.5",
	"tech_genetic_diffusion": "Unlocks fitness display",
	"tech_consciousness_copy": "Consciousness copy cost ×0.5",
	"tech_consciousness_migration": "Consciousness migration cost ×0.5",
	"tech_consciousness_negotiation": "Unlocks consciousness faction display",
	"tech_lineage_maintenance": "Inbreeding crisis probability ×0.5",
	"tech_group_mind": "Current: conditional node (no formula change yet)",
}

const TECHNOLOGY_MAIN_SCREEN_IMPACTS: Dictionary = {
	"tech_body_maintenance": "Quantitative: unlocks \"Health\"; health loss ×0.5; annual death rate ×0.5.",
	"tech_personality_computation": "Current quantitative: no main-screen formula change. Next: NPC scores visible.",
	"tech_bloodline_mapping": "Quantitative: unlocks \"Kinship to Me\" and \"Own Inbreeding\". Offspring inbreeding = parent kinship R × 0.5. Fitness always uses bloodline R.",
	"tech_metabolic_scheduling": "Quantitative: environmental income ×2; accumulated resources ×2 (24→48); rest ×2 (8→16); upkeep cost ×0.5.",
	"tech_tissue_repair": "Quantitative: treatment cost ×0.5 (12→6); treatment recovery ×2; death rate when health < 0.90 ×0.5.",
	"tech_developmental_shaping": "Quantitative: unlocks \"Fertility\"; newborn health / fertility minimums raised to 0.80 / 0.75.",
	"tech_pairing_calculation": "Quantitative: unlocks \"Kinship to Selected\"; reproduction success ×2.",
	"tech_neural_interface": "Quantitative: consciousness copy and migration resource costs each ×0.5.",
	"tech_resource_internalization": "Quantitative: unlocks \"Resources\"; environmental income ×2; accumulated resources ×2; upkeep cost ×0.5.",
	"tech_environmental_adaptation": "Quantitative: environmental income ×2; outsider acceptance cost ×0.5.",
	"tech_aging_control": "Quantitative: annual death rate above age 45 ×0.5; base health loss again ×0.5.",
	"tech_embryo_craft": "Quantitative: reproduction cost ×0.5; reproduction success ×2; newborn health / fertility minimums at least 0.85 / 0.80.",
	"tech_gamete_engineering": "Quantitative: birth inbreeding penalty ×0.5; inbreeding crisis probability ×0.5.",
	"tech_external_gestation": "Quantitative: reproduction cost again ×0.5; success ×2; fertile age cap to 62 (fertility ≥ 0.25).",
	"tech_self_inscription": "Quantitative: unlocks \"My Consciousness\" display; does not change copy / migration success rates.",
	"tech_genetic_direction_control": "Quantitative: unlocks strategy plane; strategy mutation ×0.5; birth inbreeding penalty again ×0.5. Strategy genes affect NPC preferences only, not bloodline kinship.",
	"tech_parental_recombination": "Quantitative: when shareholding genes enabled, strategy mutation again ×0.5.",
	"tech_body_part_engineering": "Quantitative: treatment recovery ×2; death rate when health < 0.70 ×0.5.",
	"tech_carrier_engineering": "Quantitative: consciousness migration resource cost ×0.5.",
	"tech_genetic_diffusion": "Quantitative: unlocks \"Fitness\". Fitness = 1 + sum of bloodline kinship R to all living individuals.",
	"tech_consciousness_copy": "Quantitative: consciousness copy cost again ×0.5.",
	"tech_consciousness_migration": "Quantitative: consciousness migration cost again ×0.5; on success original body dies, resources inherit by bloodline kinship.",
	"tech_consciousness_negotiation": "Quantitative: unlocks \"Consciousness Factions\" display; does not change negotiation formulas.",
	"tech_lineage_maintenance": "Quantitative: inbreeding crisis probability ×0.5; inheritance still allocated by bloodline kinship weight.",
	"tech_group_mind": "Current quantitative: no group-action change. Next: faction fitness totals.",
}


static func can_use_view(mode: String, researched_or_visible_technology_ids: Array[String]) -> bool:
	## Tech path: completing the corresponding node is enough. Need-based paths OR in via campaign / desk elsewhere.
	var required: Array = VIEW_UNLOCKS.get(mode, []) as Array
	if required.is_empty():
		return true
	for tech_id in required:
		if researched_or_visible_technology_ids.has(str(tech_id)):
			return true
	return false


static func can_use_view_with_need(mode: String, researched_ids: Array[String], need_unlocked: Dictionary) -> bool:
	if bool(need_unlocked.get(mode, false)):
		return true
	return can_use_view(mode, researched_ids)


static func technology_lane(technology_id: String) -> String:
	return str(TECHNOLOGY_LANE.get(technology_id, ""))


static func technology_era(technology_id: String) -> int:
	return int(TECHNOLOGY_ERA.get(technology_id, 0))


static func technology_era_name(technology_id: String) -> String:
	var era := technology_era(technology_id)
	if era >= 0 and era < ERA_NAMES.size():
		return ERA_NAMES[era]
	return ""


static func technology_name(technology_id: String) -> String:
	return str(TECHNOLOGY_NAMES.get(technology_id, technology_id))


static func all_technology_ids() -> Array[String]:
	var result: Array[String] = []
	for key in TECHNOLOGY_NAMES.keys():
		result.append(str(key))
	result.sort()
	return result


static func prerequisites_satisfied(technology_id: String, researched_ids: Array) -> bool:
	## Every incoming arrow must be settled (all direct prerequisites researched) before this node can advance.
	var researched: Dictionary = {}
	for item in researched_ids:
		researched[str(item)] = true
	for pid in direct_prerequisites(technology_id):
		if not researched.has(pid):
			return false
	return true


static func views_unlocked_by(technology_id: String) -> Array[String]:
	var result: Array[String] = []
	for mode in VIEW_UNLOCKS.keys():
		var required: Array = VIEW_UNLOCKS[mode] as Array
		if required.has(technology_id):
			result.append(str(mode))
	return result


static func direct_prerequisites(technology_id: String) -> Array[String]:
	var result: Array[String] = []
	for pair in TECHNOLOGY_EDGES:
		if pair.size() >= 2 and str(pair[1]) == technology_id:
			result.append(str(pair[0]))
	return result


static func root_technology_ids() -> Array[String]:
	## Starting nodes with no incoming arrows: only these are visible / researchable at game start.
	var result: Array[String] = []
	for tech_id in TECHNOLOGY_NAMES.keys():
		var id := str(tech_id)
		if direct_prerequisites(id).is_empty():
			result.append(id)
	result.sort()
	return result


static func direct_unlocks(technology_id: String) -> Array[String]:
	var result: Array[String] = []
	for pair in TECHNOLOGY_EDGES:
		if pair.size() >= 2 and str(pair[0]) == technology_id:
			result.append(str(pair[1]))
	return result


static func view_label(mode: String) -> String:
	return str(VIEW_LABELS.get(mode, mode))


static func view_use_hint(mode: String) -> String:
	return str(VIEW_USE_HINTS.get(mode, "After opening, related numbers appear on cards."))


static func prerequisite_closure(target_ids: Array[String]) -> Array[String]:
	## Walk back along tech-tree arrows: to \"own\" target tech, a standard state should grant all upstream nodes too.
	var preds: Dictionary = {}
	for pair in TECHNOLOGY_EDGES:
		if pair.size() < 2:
			continue
		var frm := str(pair[0])
		var too := str(pair[1])
		if not preds.has(too):
			preds[too] = []
		(preds[too] as Array).append(frm)
	var result: Dictionary = {}
	var stack: Array[String] = []
	for tid in target_ids:
		if not tid.is_empty():
			stack.append(tid)
	while not stack.is_empty():
		var id := str(stack.pop_back())
		if result.has(id):
			continue
		result[id] = true
		for pred in preds.get(id, []) as Array:
			stack.append(str(pred))
	var out: Array[String] = []
	for key in result.keys():
		out.append(str(key))
	return out


static func locked_view_hint(mode: String) -> String:
	return str(VIEW_LOCK_HINTS.get(mode, "Requires corresponding technology"))


static func all_view_technology_ids() -> Array[String]:
	var result: Array[String] = []
	for required_value in VIEW_UNLOCKS.values():
		var required: Array = required_value as Array
		for tech_id in required:
			var id := str(tech_id)
			if not result.has(id):
				result.append(id)
	return result


static func research_cost(technology_id: String) -> float:
	return research_period_cost(technology_id) * float(RESEARCH_REQUIRED_CYCLES)


static func research_period_cost(technology_id: String) -> float:
	return maxf(0.0, float(TECHNOLOGY_RESEARCH_PERIOD_COSTS.get(technology_id, 20.0)))


static func required_cycles() -> int:
	return RESEARCH_REQUIRED_CYCLES


static func effect_description(technology_id: String) -> String:
	return str(TECHNOLOGY_EFFECT_DESCRIPTIONS.get(technology_id, "Specific effect not yet defined"))


static func main_screen_impact(technology_id: String) -> String:
	return str(TECHNOLOGY_MAIN_SCREEN_IMPACTS.get(technology_id, "Impact: undefined. Effect: not yet wired to main screen."))
