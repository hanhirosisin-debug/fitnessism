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
	"kinship_self": "尚未产生需要，或未完成科技：血缘测绘",
	"kinship_selected": "尚未产生需要，或未完成科技：配对计算",
	"own_inbreeding": "尚未产生需要，或未完成科技：血缘测绘",
	"own_consciousness": "尚未产生需要，或未完成科技：自我刻录",
	"all_consciousness": "尚未产生需要，或未完成科技：意识协商",
	"fitness": "尚未产生需要，或未完成科技：遗传扩散",
	"resource": "尚未产生需要，或未完成科技：资源内化",
	"health": "尚未产生需要，或未完成科技：身体维持",
	"fertility": "尚未产生需要，或未完成科技：发育塑形",
	"strategy_plane": "尚未产生需要，或未完成科技：遗传方向控制",
}

## 视角已解锁后的用途提示（点开后数字才写到卡上 / 图上）。
const VIEW_USE_HINTS: Dictionary = {
	"health": "点开后卡上显示健康。",
	"fertility": "点开后卡上显示生育能力。",
	"resource": "点开后卡上显示资源。",
	"kinship_self": "点开后卡上显示与你的亲缘 R。",
	"kinship_selected": "点开后显示与当前选中者的亲缘 R。",
	"own_inbreeding": "点开后卡上显示近交 F。",
	"fitness": "点开后显示适合度。",
	"strategy_plane": "点开后显示可遗传策略倾向。",
	"own_consciousness": "点开后标出你的意识控制的身体。",
	"all_consciousness": "点开后显示场上意识势力分布。",
}

## 视角按钮显示名（桌面 / 亲缘图共用语义）
const VIEW_LABELS: Dictionary = {
	"health": "健康",
	"fertility": "生育",
	"resource": "资源",
	"kinship_self": "与我亲缘",
	"kinship_selected": "与选中亲缘",
	"own_inbreeding": "自身近交",
	"fitness": "适合",
	"strategy_plane": "策略平面",
	"own_consciousness": "我的意识",
	"all_consciousness": "意识势力",
}

## 视角按钮大致出现顺序（随树推进常见顺序），仍以各视角对应科技前置为准。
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

## 科技树箭头（权威结构：生长道 / 生育道 / 意识道 + 跨线边）。
## 解锁只认这些前置箭头，不认开局战役拍序，也不认「前期/中期/后期」叙事分段。
## TECHNOLOGY_ERA 仅供桌面脉络排版分列，不是科技逻辑。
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

## 节点所属道（生长 / 生育 / 意识）。跨线边仍以 TECHNOLOGY_EDGES 为准。
const TECHNOLOGY_LANE: Dictionary = {
	"tech_bloodline_mapping": "生育", "tech_pairing_calculation": "生育", "tech_embryo_craft": "生育",
	"tech_gamete_engineering": "生育", "tech_external_gestation": "生育",
	"tech_genetic_direction_control": "生育", "tech_parental_recombination": "生育",
	"tech_genetic_diffusion": "生育", "tech_lineage_maintenance": "生育",
	"tech_body_maintenance": "生长", "tech_metabolic_scheduling": "生长", "tech_tissue_repair": "生长",
	"tech_developmental_shaping": "生长", "tech_resource_internalization": "生长", "tech_aging_control": "生长",
	"tech_environmental_adaptation": "生长", "tech_body_part_engineering": "生长", "tech_carrier_engineering": "生长",
	"tech_personality_computation": "意识", "tech_neural_interface": "意识", "tech_self_inscription": "意识",
	"tech_consciousness_copy": "意识", "tech_consciousness_migration": "意识",
	"tech_consciousness_negotiation": "意识", "tech_group_mind": "意识",
}

## 仅桌面脉络排版用的大致列位置（0/1/2），不是解锁条件，也不是战役前中后期。
const TECHNOLOGY_ERA: Dictionary = {
	# 0 左列 1 中列 2 右列（排版）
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

const ERA_NAMES: Array[String] = ["起点", "扩展", "深层"]
const LANE_ORDER: Array[String] = ["生长", "生育", "意识"]

const TECHNOLOGY_NAMES: Dictionary = {
	"tech_bloodline_mapping": "血缘测绘",
	"tech_pairing_calculation": "配对计算",
	"tech_embryo_craft": "胚胎工艺",
	"tech_gamete_engineering": "配子工程",
	"tech_external_gestation": "妊娠外置",
	"tech_genetic_direction_control": "遗传方向控制",
	"tech_parental_recombination": "亲本重组",
	"tech_genetic_diffusion": "遗传扩散",
	"tech_lineage_maintenance": "谱系维护",
	"tech_body_maintenance": "身体维持",
	"tech_metabolic_scheduling": "代谢调度",
	"tech_tissue_repair": "组织修复",
	"tech_developmental_shaping": "发育塑形",
	"tech_resource_internalization": "资源内化",
	"tech_aging_control": "衰老控制",
	"tech_environmental_adaptation": "环境适应",
	"tech_body_part_engineering": "身体部件工程",
	"tech_carrier_engineering": "载体工程",
	"tech_personality_computation": "人格计算",
	"tech_neural_interface": "神经接口",
	"tech_self_inscription": "自我刻录",
	"tech_consciousness_copy": "意识复制",
	"tech_consciousness_migration": "意识迁移",
	"tech_consciousness_negotiation": "意识协商",
	"tech_group_mind": "群体心智",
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
	"tech_body_maintenance": "解锁健康显示；健康损耗×0.5，年死亡率×0.5",
	"tech_personality_computation": "当前：条件节点（暂不改公式）",
	"tech_bloodline_mapping": "解锁亲缘/近交显示",
	"tech_metabolic_scheduling": "环境收入×2，积累资源×2，休整×2，维护成本×0.5",
	"tech_tissue_repair": "治疗成本×0.5，治疗恢复×2；低健康死亡率×0.5",
	"tech_developmental_shaping": "解锁生育显示；新生儿体质下限大幅提高",
	"tech_pairing_calculation": "解锁指定对象亲缘；繁殖成功率×2",
	"tech_neural_interface": "意识复制/迁移资源成本×0.5",
	"tech_resource_internalization": "解锁资源显示；环境收入×2，积累×2，维护×0.5",
	"tech_environmental_adaptation": "环境收入×2；接纳外来者成本×0.5",
	"tech_aging_control": "45岁以上死亡率×0.5；健康损耗再×0.5",
	"tech_embryo_craft": "繁殖成本×0.5；繁殖成功率×2；新生儿下限提高",
	"tech_gamete_engineering": "近交惩罚×0.5；近交危机概率×0.5",
	"tech_external_gestation": "繁殖成本再×0.5；成功率×2；生育年龄上限至62",
	"tech_self_inscription": "解锁我的意识显示",
	"tech_genetic_direction_control": "解锁策略平面；策略变异×0.5；近交惩罚再×0.5",
	"tech_parental_recombination": "开启持股基因时策略变异再×0.5",
	"tech_body_part_engineering": "治疗恢复×2；低健康死亡率×0.5",
	"tech_carrier_engineering": "意识迁移成本×0.5",
	"tech_genetic_diffusion": "解锁适合度显示",
	"tech_consciousness_copy": "意识复制成本×0.5",
	"tech_consciousness_migration": "意识迁移成本×0.5",
	"tech_consciousness_negotiation": "解锁意识势力显示",
	"tech_lineage_maintenance": "近交危机概率×0.5",
	"tech_group_mind": "当前：条件节点（暂不改公式）",
}

const TECHNOLOGY_MAIN_SCREEN_IMPACTS: Dictionary = {
	"tech_body_maintenance": "定量：解锁“健康”；健康损耗×0.5；年死亡率×0.5。",
	"tech_personality_computation": "当前定量：不改主界面公式。下一步：NPC评分可见。",
	"tech_bloodline_mapping": "定量：解锁“与我亲缘”“自身近交”。子代近交=父母亲缘R×0.5。适合度始终用血缘R。",
	"tech_metabolic_scheduling": "定量：环境收入×2；积累资源×2（24→48）；休整×2（8→16）；维护成本×0.5。",
	"tech_tissue_repair": "定量：治疗成本×0.5（12→6）；治疗恢复×2；健康<0.90 时死亡率×0.5。",
	"tech_developmental_shaping": "定量：解锁“生育”；新生儿健康/生育最低值提到 0.80/0.75。",
	"tech_pairing_calculation": "定量：解锁“与选中亲缘”；繁殖成功率×2。",
	"tech_neural_interface": "定量：意识复制与迁移资源成本各×0.5。",
	"tech_resource_internalization": "定量：解锁“资源”；环境收入×2；积累资源×2；维护成本×0.5。",
	"tech_environmental_adaptation": "定量：环境收入×2；接纳外来者成本×0.5。",
	"tech_aging_control": "定量：45岁以上年死亡率×0.5；基础健康损耗再×0.5。",
	"tech_embryo_craft": "定量：繁殖成本×0.5；繁殖成功率×2；新生儿健康/生育最低至少 0.85/0.80。",
	"tech_gamete_engineering": "定量：出生近交惩罚×0.5；近交危机概率×0.5。",
	"tech_external_gestation": "定量：繁殖成本再×0.5；成功率×2；可生育年龄上限到62（生育值≥0.25）。",
	"tech_self_inscription": "定量：解锁“我的意识”显示；不改复制/迁移成功率。",
	"tech_genetic_direction_control": "定量：解锁策略平面；策略变异×0.5；出生近交惩罚再×0.5。策略基因只影响NPC偏好，不替代血缘亲缘。",
	"tech_parental_recombination": "定量：开启持股基因时，策略变异再×0.5。",
	"tech_body_part_engineering": "定量：治疗恢复×2；健康<0.70 时死亡率×0.5。",
	"tech_carrier_engineering": "定量：意识迁移资源成本×0.5。",
	"tech_genetic_diffusion": "定量：解锁“适合”。适合度=1+与所有存活个体的血缘亲缘R之和。",
	"tech_consciousness_copy": "定量：意识复制成本再×0.5。",
	"tech_consciousness_migration": "定量：意识迁移成本再×0.5；成功后原身体死亡，资源按血缘亲缘继承。",
	"tech_consciousness_negotiation": "定量：解锁“意识势力”显示；不改协商公式。",
	"tech_lineage_maintenance": "定量：近交危机概率×0.5；遗产仍按血缘亲缘权重分配。",
	"tech_group_mind": "当前定量：不改群体行动。下一步：阵营适合度总和。",
}


static func can_use_view(mode: String, researched_or_visible_technology_ids: Array[String]) -> bool:
	## 科技路径：已研究完成对应节点即可。需要路径由战役/桌面另行 OR。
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
	## 左边箭头全部已结算（直接前置均已研究完成）才能发展该节点。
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
	## 无任何前置箭头的起点：开局只能先看到/研究这些。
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
	return str(VIEW_USE_HINTS.get(mode, "点开后，相关数字才会写到卡上。"))


static func prerequisite_closure(target_ids: Array[String]) -> Array[String]:
	## 沿科技树箭头回溯：要「拥有」目标科技，标准局面应连同全部上游一起授予。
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
	return str(VIEW_LOCK_HINTS.get(mode, "需要对应科技"))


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
	return str(TECHNOLOGY_EFFECT_DESCRIPTIONS.get(technology_id, "暂未定义具体功能"))


static func main_screen_impact(technology_id: String) -> String:
	return str(TECHNOLOGY_MAIN_SCREEN_IMPACTS.get(technology_id, "影响：未定义。效果：暂未接入主界面。"))
