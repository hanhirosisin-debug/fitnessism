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
	"kinship_self": "需要科技：血缘测绘",
	"kinship_selected": "需要科技：配对计算",
	"own_inbreeding": "需要科技：血缘测绘",
	"own_consciousness": "需要科技：自我刻录",
	"all_consciousness": "需要科技：意识协商",
	"fitness": "需要科技：遗传扩散",
	"resource": "需要科技：资源内化",
	"health": "需要科技：身体维持",
	"fertility": "需要科技：发育塑形",
	"strategy_plane": "需要科技：遗传方向控制",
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
	"tech_personality_computation": "当前：科技树条件节点（暂不改公式）",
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
	"tech_group_mind": "当前：科技树条件节点（暂不改公式）",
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


static func can_use_view(mode: String, visible_technology_ids: Array[String]) -> bool:
	var required: Array = VIEW_UNLOCKS.get(mode, []) as Array
	if required.is_empty():
		return true
	for tech_id in required:
		if visible_technology_ids.has(str(tech_id)):
			return true
	return false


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
