class_name CampaignSpine
extends RefCounted

## Game philosophy spine (compatible with legacy stage indices).
## This is not a breeding game: the player starts from a body that will die and gradually discovers that "I" may reassemble through kin, lineage, tech, and consciousness.
## Four layers of meaning: bodily survival → kin continuation → lineage/population → tech and consciousness boundaries.
## The desk is the player's surface; the family pool is the world behind the scenes. Research is an attempt to rewrite boundaries, not a fifth main line.
## Long campaign progress follows OpeningCampaignCurriculum; this file keeps stage copy and compatible dredge flags.

const CHAPTER_COUNT := 8

const DESK_LINES := {
	0: "The body burns and ages. First, get this body through the next cycle.",
	1: "Others enter your calculations: giving to kin extends your interests beyond the body.",
	2: "Kin investment appears. The other party has their own interests and will not cooperate unconditionally.",
	3: "Offspring land on the table. They are not you, yet they change death's arithmetic.",
	4: "When tending the body alone is not enough, you turn to research: rewrite the visible rules.",
	5: "Inbreeding is the cost of a closed loop. Lineage starts demanding a new reckoning.",
	6: "New blood arrives and dilutes isolation. Population strategy begins to outweigh a single individual.",
	7: "The body is not enough in the end. Copying and transfer push the boundary of \"I\" into consciousness.",
}


const CHAPTERS := {
	0: {"id": "body", "title": "Body", "short": "Survival", "detail": "Bodily survival", "desk_hint": "Stay alive", "pool_hint": "Body"},
	1: {"id": "kin", "title": "Kin", "short": "Give", "detail": "Kin continuation", "desk_hint": "[Give]", "pool_hint": "Relatives"},
	2: {"id": "invest", "title": "Kin Investment", "short": "Reproduce", "detail": "Gene spread", "desk_hint": "[Reproduce]", "pool_hint": "Candidates"},
	3: {"id": "lineage", "title": "Lineage", "short": "Offspring", "detail": "Offspring and relationships", "desk_hint": "Offspring", "pool_hint": "Kin"},
	4: {"id": "research", "title": "Research", "short": "Research", "detail": "Rewrite the rules", "desk_hint": "Research", "pool_hint": "Fitness"},
	5: {"id": "inbreeding", "title": "Cost of Isolation", "short": "Inbreeding", "detail": "Inbreeding pressure", "desk_hint": "Inbreeding", "pool_hint": "Own inbreeding"},
	6: {"id": "network", "title": "New Blood", "short": "Outsiders", "detail": "Population strategy", "desk_hint": "Outsiders", "pool_hint": "Outsiders"},
	7: {"id": "consciousness", "title": "Consciousness", "short": "Consciousness", "detail": "Boundary reassembly", "desk_hint": "Consciousness", "pool_hint": "Donor/Recipient"},
}


static func dredge_flags(body_act: int, body_done: bool, stage: int, victory: bool) -> Dictionary:
	var _act := clampi(body_act, 1, 5)
	return {
		"work": true,
		"survival": true,
		"growth": true,
		"body": true,
		"funds": true,
		"job": true,
		"next_turn": false,
		"give": body_done and stage >= 1,
		"relative_card": body_done and stage >= 1,
		"reproduce": body_done and stage >= 2,
		"mate_card": body_done and stage >= 2,
		"child_cards": body_done and stage >= 3,
		"call_research": false,
		"research_card": body_done and stage >= 4,
		"research_slot": body_done and stage >= 4,
		"outsider": body_done and stage >= 6,
		"consciousness": body_done and stage >= 7,
		"call_pool": body_done and stage >= 0,
		"victory": victory,
	}


static func desk_line(stage: int, victory: bool = false) -> String:
	if victory:
		return "Continuation holds. Fitness is a measure, not the finish line—the body's \"1\" can vanish."
	return str(DESK_LINES.get(clampi(stage, 0, CHAPTER_COUNT - 1), ""))


static func chapter(stage: int) -> Dictionary:
	var key := clampi(stage, 0, CHAPTER_COUNT - 1)
	return (CHAPTERS.get(key, CHAPTERS[0]) as Dictionary).duplicate(true)


static func title(stage: int) -> String:
	return str(chapter(stage).get("title", ""))


static func short(stage: int) -> String:
	return str(chapter(stage).get("short", ""))


static func detail(stage: int) -> String:
	return str(chapter(stage).get("detail", ""))


static func progress_label(stage: int, started: bool, victory: bool) -> String:
	if victory:
		return "Continuation structure reassembled"
	if not started:
		return "Not started"
	return "Layer %d · %s" % [clampi(stage, 0, CHAPTER_COUNT - 1) + 1, title(stage)]


## Core question: when the body must die, what still counts as \"I survived\"?
static func core_question() -> String:
	return "When the body must die, what still counts as \"I survived\"?"
