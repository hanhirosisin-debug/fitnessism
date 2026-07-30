class_name ResearchStoryArchive
extends RefCounted

const ResearchUnlockRegistry = preload("res://scripts/research_unlock_registry.gd")

## Core loop: survival, growth, reproduction. The tech tree is the protagonist's own research attempts to solve problems that grow out of that loop.
## Each card = a pain you've already hit → written as research you can push forward. Not system-dropped rewards.

const THEME_LINE := "The body dies. Kinship, lineage, technology, consciousness—what still counts as \"I survived\"?"

## object / story / condition / after / whisper
const STORIES: Dictionary = {
	"tech_body_maintenance": {
		"object": "Body Maintenance",
		"story": "You've fed yourself many times and still collapse without warning. It gnaws at you: where does health actually live? You decide to pull it out of the background—see it first, then talk about staying alive.",
		"condition": "Available from the start. First step on the Growth path.",
		"after": "Unlocks health display; body wear and annual death risk both ease.",
		"whisper": "See the body first.",
	},
	"tech_metabolic_scheduling": {
		"object": "Metabolic Scheduling",
		"story": "When [Survival] comes to collect, it always feels like a gamble. You wonder: can eating, rest, and spending be put on a rhythm instead of luck alone?",
		"condition": "Requires: Body Maintenance.",
		"after": "Resources arrive more often, upkeep costs less; rest and accumulation work better too.",
		"whisper": "Schedule survival.",
	},
	"tech_tissue_repair": {
		"object": "Tissue Repair",
		"story": "When something splits open, all you can do is wait—and you hate that. You want healing as a process: stitch, patch, nurture—prayer replaced by procedure.",
		"condition": "Requires: Body Maintenance.",
		"after": "Treatment costs less and recovery is faster; you're less likely to die while weak.",
		"whisper": "Close the cracks.",
	},
	"tech_developmental_shaping": {
		"object": "Developmental Shaping",
		"story": "Offspring land like dice rolls and it terrifies you. You want to raise the floor in that brief window of formation—not only mourn afterward.",
		"condition": "Requires: Body Maintenance.",
		"after": "Unlocks fertility display; newborn constitution floor rises.",
		"whisper": "Intervene at formation.",
	},
	"tech_resource_internalization": {
		"object": "Resource Internalization",
		"story": "The ledger sits outside, strength sits inside, and when they don't match you panic. You want them counted as one thing—flow you can actually see.",
		"condition": "Requires: Metabolic Scheduling.",
		"after": "Unlocks resource display; income and upkeep improve again.",
		"whisper": "Count the ledger in the body.",
	},
	"tech_environmental_adaptation": {
		"object": "Environmental Adaptation",
		"story": "When inbreeding presses down, you think of the outside. Outsiders are another climate—you want to stand beside difference and let new blood in.",
		"condition": "Requires: Metabolic Scheduling, or Developmental Shaping.",
		"after": "Environmental income rises; recruiting outsiders costs less.",
		"whisper": "Difference can live too.",
	},
	"tech_aging_control": {
		"object": "Aging Control",
		"story": "Year after year the cliff after middle age gets steeper. You don't expect to reverse time—just negotiate the slope.",
		"condition": "Requires: Tissue Repair.",
		"after": "Elders survive better; daily health loss eases further.",
		"whisper": "Negotiate with time.",
	},
	"tech_body_part_engineering": {
		"object": "Body Part Engineering",
		"story": "Repair hits a wall and it's still this shell. Then it hits you: if the body is a vessel, vessels can swap parts—frightening, but honest.",
		"condition": "Requires: Aging Control, and External Gestation.",
		"after": "Treatment recovery strengthens; death risk while critically weak drops further.",
		"whisper": "Vessels can be modified.",
	},
	"tech_carrier_engineering": {
		"object": "Carrier Engineering",
		"story": "You already doubt whether \"I\" can move house. To move, you need a shell that fits—and that thought didn't fall from the sky; death forced it.",
		"condition": "Requires: Body Part Engineering.",
		"after": "Consciousness migration costs less.",
		"whisper": "Prepare a shell for the move.",
	},
	"tech_bloodline_mapping": {
		"object": "Bloodline Mapping",
		"story": "More people on the table every day; who connects to whom you only feel. Feeling isn't enough. You want a map: where kinship sits, where inbreeding pools.",
		"condition": "Available from the start. First step on the Reproduction path.",
		"after": "Unlocks kinship and inbreeding display.",
		"whisper": "Draw the relationships first.",
	},
	"tech_personality_computation": {
		"object": "Personality Computation",
		"story": "Others aren't backdrop. Preferences, fears, self-interest—all comparable. Something that chooses lives inside every body.",
		"condition": "Available from the start. First step on the Consciousness path.",
		"after": "Personality enters the calculable field; later interfaces and inscription build on this.",
		"whisper": "Admit that others choose.",
	},
	"tech_pairing_calculation": {
		"object": "Pairing Calculation",
		"story": "Mating needn't rely on taboo or luck alone. Read kinship against specific people; turn \"worth reproducing\" into a judgment.",
		"condition": "Requires: Bloodline Mapping, and Personality Computation.",
		"after": "View kinship with the selected individual; reproduction success rate rises.",
		"whisper": "Make mating a judgment.",
	},
	"tech_embryo_craft": {
		"object": "Embryo Craft",
		"story": "If you decide to leave offspring, you should make fewer mistakes before they have names.",
		"condition": "Requires: Pairing Calculation, and Environmental Adaptation.",
		"after": "Reproduction costs less and is steadier; newborn floor rises again.",
		"whisper": "Fewer mistakes while nameless.",
	},
	"tech_gamete_engineering": {
		"object": "Gamete Engineering",
		"story": "Inbreeding's weight can be discussed before union—you can't erase bloodlines, but you can lighten the debt pressed onto children.",
		"condition": "Requires: Embryo Craft.",
		"after": "Inbreeding penalties on constitution and crisis ease.",
		"whisper": "Lighten the curse before union.",
	},
	"tech_external_gestation": {
		"object": "External Gestation",
		"story": "Gestation can leave a single body and enter a more controllable shell. The sting remains, but more people live because of it.",
		"condition": "Requires: Embryo Craft.",
		"after": "Reproduction costs drop again, success rises; upper fertile age limit extends.",
		"whisper": "Move gestation somewhere controllable.",
	},
	"tech_genetic_direction_control": {
		"object": "Genetic Direction Control",
		"story": "Strategic preference needn't wander completely at random. You start to see the plane—and gently hold the direction.",
		"condition": "Requires: Gamete Engineering.",
		"after": "Unlocks strategy plane; mutation converges; inbreeding penalty eases again.",
		"whisper": "Give heredity a direction.",
	},
	"tech_parental_recombination": {
		"object": "Parental Recombination",
		"story": "The cards parents leave can be rearranged more carefully. \"What to keep\" no longer depends on dice alone.",
		"condition": "Requires: Gamete Engineering.",
		"after": "When shareholding genes are enabled, strategy variation converges further.",
		"whisper": "Rearrange the cards parents left.",
	},
	"tech_genetic_diffusion": {
		"object": "Genetic Diffusion",
		"story": "Fitness takes shape: not a score game, but how much you still connect to the web of kin who remain alive.",
		"condition": "Requires: Genetic Direction Control, or Parental Recombination.",
		"after": "Unlocks fitness display.",
		"whisper": "See yourself seep into who survives.",
	},
	"tech_lineage_maintenance": {
		"object": "Lineage Maintenance",
		"story": "Lineages silt up; they can also be cleared. Inbreeding crisis is a blocked pipe—maintenance isn't romance, it's keeping bloodlines passable.",
		"condition": "Requires: Genetic Diffusion, and Group Mind.",
		"after": "Inbreeding crisis eases; inheritance still flows by bloodline weight.",
		"whisper": "Clear the lineage.",
	},
	"tech_neural_interface": {
		"object": "Neural Interface",
		"story": "Thought gets an exit for the first time. A channel for copy and migration—dangerous, but unavoidable from here on.",
		"condition": "Requires: Tissue Repair.",
		"after": "Resource cost of consciousness copy and migration drops.",
		"whisper": "Give thought an exit.",
	},
	"tech_self_inscription": {
		"object": "Self-Inscription",
		"story": "The self can be written down—a format you can carry away. Bodies die; inscription can remain.",
		"condition": "Requires: Neural Interface, and Personality Computation.",
		"after": "Unlocks \"My Consciousness\" display; copy and migration's subject steps forward.",
		"whisper": "Write the self so it can be carried.",
	},
	"tech_consciousness_copy": {
		"object": "Consciousness Copy",
		"story": "One consciousness, two echoes. No promise of eternity—only that at least one draft of \"me\" keeps running.",
		"condition": "Requires: Self-Inscription.",
		"after": "Consciousness copy costs less.",
		"whisper": "Leave a draft that keeps running.",
	},
	"tech_consciousness_migration": {
		"object": "Consciousness Migration",
		"story": "Old shell goes dark; new shell ignites. More decisive than copy: you bet on continuity, not backup.",
		"condition": "Requires: Self-Inscription; deep tiers often meet Carrier Engineering.",
		"after": "Migration costs less; on success the old body ends and resources inherit by bloodline kinship.",
		"whisper": "Extinguish one lamp, light another.",
	},
	"tech_consciousness_negotiation": {
		"object": "Consciousness Negotiation",
		"story": "When several \"I\"s exist at once, boundaries and authority matter. Consciousness is no longer a private room.",
		"condition": "Requires: Consciousness Copy, or Consciousness Migration.",
		"after": "Unlocks consciousness faction display.",
		"whisper": "Multiple \"I\"s must negotiate.",
	},
	"tech_group_mind": {
		"object": "Group Mind",
		"story": "The limit where boundaries dissolve: if fitness sums by faction, individual death is more like a cell shedding. Be careful.",
		"condition": "Requires: Consciousness Negotiation.",
		"after": "Opens group-layer conditions; later, faction fitness can enter evaluation.",
		"whisper": "Individual death like a cell shedding.",
	},
}


static func has_story(technology_id: String) -> bool:
	return STORIES.has(technology_id)


static func dossier(technology_id: String) -> Dictionary:
	## Legacy alias for story_entry.
	return story_entry(technology_id)


static func story_entry(technology_id: String) -> Dictionary:
	if STORIES.has(technology_id):
		return (STORIES[technology_id] as Dictionary).duplicate(true)
	var fallback_name := ResearchUnlockRegistry.technology_name(technology_id)
	return {
		"object": fallback_name,
		"story": "This hasn't been written into the desk notes yet.",
		"condition": "Complete every technology on the arrows to the left first.",
		"after": ResearchUnlockRegistry.effect_description(technology_id),
		"whisper": fallback_name,
	}


static func designation(_technology_id: String) -> String:
	return ""


static func whisper(technology_id: String) -> String:
	return str(story_entry(technology_id).get("whisper", ""))


static func story(technology_id: String) -> String:
	return str(story_entry(technology_id).get("story", ""))


static func condition(technology_id: String) -> String:
	return str(story_entry(technology_id).get("condition", ""))


static func after(technology_id: String) -> String:
	return str(story_entry(technology_id).get("after", ""))


static func card_body_lines(technology_id: String, status: String, progress: int, required: int, period_cost: String) -> String:
	## Card face keeps only identifying info; open the inspector for full notes.
	var d := story_entry(technology_id)
	return "%s\n\n%s\n%d/%d\n%s per period" % [
		str(d.get("object", technology_id)),
		status,
		progress,
		required,
		period_cost,
	]


static func inspector_blocks(technology_id: String) -> Array[Dictionary]:
	var d := story_entry(technology_id)
	var blocks: Array[Dictionary] = []
	blocks.append({"kind": "title", "text": str(d.get("object", technology_id))})
	blocks.append({"kind": "motto", "text": THEME_LINE})
	blocks.append({"kind": "section", "label": "Story", "text": str(d.get("story", ""))})
	blocks.append({"kind": "section", "label": "How to unlock", "text": str(d.get("condition", ""))})
	blocks.append({"kind": "section", "label": "Once complete", "text": str(d.get("after", ""))})
	return blocks


static func completion_banner(technology_id: String) -> String:
	var d := story_entry(technology_id)
	return "Research complete — \"%s\": %s" % [
		str(d.get("object", technology_id)),
		str(d.get("after", "")),
	]


static func progress_banner(technology_id: String, progress: int, required: int) -> String:
	var d := story_entry(technology_id)
	return "Research progress — \"%s\": %d/%d" % [
		str(d.get("object", technology_id)),
		progress,
		required,
	]
