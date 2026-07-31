class_name ResearchStoryArchive
extends RefCounted

const ResearchUnlockRegistry = preload("res://scripts/research_unlock_registry.gd")

## 核心是生存、生长、繁殖。科技树是主角为解决这些循环里长出的问题，自己动手做的研究尝试。
## 每张卡 = 一个已撞过的疼 → 写成可推进的研究手续。不是系统掉奖励。

const THEME_LINE := "身体会死。亲缘、谱系、科技与意识——什么还算「我活下去了」？"

## object / story / condition / after / whisper
const STORIES: Dictionary = {
	"tech_body_maintenance": {
		"object": "身体维持",
		"story": "你喂过自己很多次，仍会突然垮。你开始烦：健康到底在哪？你决定把它从背景里揪出来——先看见，再谈活下去。",
		"condition": "开局就能做。生长道的第一步。",
		"after": "解锁健康显示；身体损耗与年死亡风险都会减轻。",
		"whisper": "先看见身体。",
	},
	"tech_metabolic_scheduling": {
		"object": "代谢调度",
		"story": "【生存】来取钱时你总像在赌。你想：进食、休息、消耗能不能排进节奏，别再全靠运气。",
		"condition": "需要先完成：身体维持。",
		"after": "资源进账更勤，维护更省；休整与积累也更有效。",
		"whisper": "给过活排班。",
	},
	"tech_tissue_repair": {
		"object": "组织修复",
		"story": "裂开了只能等，你不甘心。你想把治疗做成工序：缝、补、养——祈祷换成手续。",
		"condition": "需要先完成：身体维持。",
		"after": "治疗更便宜、恢复更快；虚弱时更不容易死。",
		"whisper": "让裂痕合上。",
	},
	"tech_developmental_shaping": {
		"object": "发育塑形",
		"story": "子代落地像掷骰，你看着发慌。你想在成形那一小段窗口多给一点底线，别只剩事后哀悼。",
		"condition": "需要先完成：身体维持。",
		"after": "解锁生育显示；新生儿体质下限提高。",
		"whisper": "在成形时插手。",
	},
	"tech_resource_internalization": {
		"object": "资源内化",
		"story": "账在外面，力气在里面，两边对不上你就慌。你想把它们算成同一件事，好看得见流动。",
		"condition": "需要先完成：代谢调度。",
		"after": "解锁资源显示；进账与维护再次改善。",
		"whisper": "把账算进身体里。",
	},
	"tech_environmental_adaptation": {
		"object": "环境适应",
		"story": "近交压住你时，你会想到外面。外来者像另一种气候——你想学会站在差异旁边，让新血进得来。",
		"condition": "需要先完成：代谢调度，或发育塑形。",
		"after": "环境收入提高；招募外来者更便宜。",
		"whisper": "差异也能活。",
	},
	"tech_aging_control": {
		"object": "衰老控制",
		"story": "年一圈圈转，中年后的悬崖越来越陡。你不奢求逆转时间，只想跟它谈一谈坡度。",
		"condition": "需要先完成：组织修复。",
		"after": "年长者更耐死；日常健康损耗再减轻。",
		"whisper": "跟时间谈判。",
	},
	"tech_body_part_engineering": {
		"object": "身体部件工程",
		"story": "修到尽头仍是这具壳。你忽然想到：若身体是容器，容器当然能换零件——吓人，但诚实。",
		"condition": "需要先完成：衰老控制，以及妊娠外置。",
		"after": "治疗恢复更强；极度虚弱时死亡风险再降。",
		"whisper": "容器可以改。",
	},
	"tech_carrier_engineering": {
		"object": "载体工程",
		"story": "你已经怀疑「我」能否搬家。要搬家，就得先有配得上的壳——这念头不是天上掉的，是死逼出来的。",
		"condition": "需要先完成：身体部件工程。",
		"after": "意识迁移更省资源。",
		"whisper": "为搬家准备壳。",
	},
	"tech_bloodline_mapping": {
		"object": "血缘测绘",
		"story": "桌上人越来越多，谁连着谁你只靠感觉。感觉不够用了。你想画一张图：亲缘在哪，近交在哪淤积。",
		"condition": "开局就能做。生育道的第一步。",
		"after": "解锁亲缘与近交显示。",
		"whisper": "先画出关系。",
	},
	"tech_personality_computation": {
		"object": "人格计算",
		"story": "别人不是背景板。偏好、恐惧、趋利都可以被比较——每个身体里都住着会选择的东西。",
		"condition": "开局就能做。意识道的第一步。",
		"after": "人格进入可计算的现场；后续接口与刻录都踩在这上面。",
		"whisper": "承认别人会选择。",
	},
	"tech_pairing_calculation": {
		"object": "配对计算",
		"story": "婚配不必只靠忌讳或运气。对着具体的人读亲缘，把「值不值得生」变成判断。",
		"condition": "需要先完成：血缘测绘，以及人格计算。",
		"after": "可查看与选中者的亲缘；生殖成功率提高。",
		"whisper": "把婚配做成判断。",
	},
	"tech_embryo_craft": {
		"object": "胚胎工艺",
		"story": "若决定留下子代，就该在他们还没名字之前少犯一点错。",
		"condition": "需要先完成：配对计算，以及环境适应。",
		"after": "生殖更省、更稳；新生儿底线再提高。",
		"whisper": "在无名之时少错。",
	},
	"tech_gamete_engineering": {
		"object": "配子工程",
		"story": "近交的重量可以从结合之前谈起——不能消灭血缘，但能减轻压在孩子背上的债。",
		"condition": "需要先完成：胚胎工艺。",
		"after": "近交对体质与危机的惩罚减轻。",
		"whisper": "在结合前减轻诅咒。",
	},
	"tech_external_gestation": {
		"object": "妊娠外置",
		"story": "孕育可以离开单一身体，进入更可控的外壳。刺痛仍在，但更多人因此活下来。",
		"condition": "需要先完成：胚胎工艺。",
		"after": "生殖成本再降、成功率再升；可生育年龄上限延后。",
		"whisper": "把孕育搬进可控处。",
	},
	"tech_genetic_direction_control": {
		"object": "遗传方向控制",
		"story": "策略偏好不必完全随机游走。你开始看见那张平面，并轻轻按住方向。",
		"condition": "需要先完成：配子工程。",
		"after": "解锁策略平面；变异收敛；近交惩罚再减。",
		"whisper": "给遗传一个方向。",
	},
	"tech_parental_recombination": {
		"object": "亲本重组",
		"story": "父母留下的牌可以更精心地重排。「留下什么」不再只靠掷骰。",
		"condition": "需要先完成：配子工程。",
		"after": "开启持股基因时，策略变异进一步收敛。",
		"whisper": "重排父母留下的牌。",
	},
	"tech_genetic_diffusion": {
		"object": "遗传扩散",
		"story": "适合度显形：不是分数游戏，是你与仍活着的血缘网之间还连着多少。",
		"condition": "需要先完成：遗传方向控制，或亲本重组。",
		"after": "解锁适合度显示。",
		"whisper": "看见自己渗进谁的存活。",
	},
	"tech_lineage_maintenance": {
		"object": "谱系维护",
		"story": "谱系会淤积，也可以清通。近交危机像堵住的管道——维护不是浪漫，是让血脉继续可通行。",
		"condition": "需要先完成：遗传扩散，以及群体心智。",
		"after": "近交危机缓解；遗产仍按血缘权重流动。",
		"whisper": "给谱系清淤。",
	},
	"tech_neural_interface": {
		"object": "神经接口",
		"story": "思想第一次有了出口。为复制与迁移准备通道——危险，但往后都绕不开。",
		"condition": "需要先完成：组织修复。",
		"after": "意识复制与迁移的资源代价下降。",
		"whisper": "给思想开出口。",
	},
	"tech_self_inscription": {
		"object": "自我刻录",
		"story": "自我可以被写下，成为可带走的格式。身体会死；刻录可以留下。",
		"condition": "需要先完成：神经接口，以及人格计算。",
		"after": "解锁「我的意识」显示；复制与迁移的主语站到台前。",
		"whisper": "把自我写成可带走的。",
	},
	"tech_consciousness_copy": {
		"object": "意识复制",
		"story": "一份意识，两处回声。不保证永恒，只保证至少有一份「我」的草稿还在跑。",
		"condition": "需要先完成：自我刻录。",
		"after": "意识复制更便宜。",
		"whisper": "留下一份会跑的草稿。",
	},
	"tech_consciousness_migration": {
		"object": "意识迁移",
		"story": "旧壳熄灭，新壳点火。比复制更决绝：赌的是连续性，不是备份。",
		"condition": "需要先完成：自我刻录；深层常与载体工程交汇。",
		"after": "迁移更省；成功后旧身体结束，资源按血缘亲缘继承。",
		"whisper": "熄一盏灯，点另一盏。",
	},
	"tech_consciousness_negotiation": {
		"object": "意识协商",
		"story": "多个「我」同时存在时，需要边界与谁说了算。意识不再只是私人密室。",
		"condition": "需要先完成：意识复制，或意识迁移。",
		"after": "解锁意识势力显示。",
		"whisper": "多个「我」要谈判。",
	},
	"tech_group_mind": {
		"object": "群体心智",
		"story": "边界溶解的极限：若适合度以阵营合计，个人死亡更像细胞脱落。谨慎。",
		"condition": "需要先完成：意识协商。",
		"after": "打开群体层条件；后续可将阵营适合度纳入评价。",
		"whisper": "个人死亡像细胞脱落。",
	},
}


static func has_story(technology_id: String) -> bool:
	return STORIES.has(technology_id)


static func dossier(technology_id: String) -> Dictionary:
	## 兼容旧调用名。
	return story_entry(technology_id)


static func story_entry(technology_id: String) -> Dictionary:
	if STORIES.has(technology_id):
		return (STORIES[technology_id] as Dictionary).duplicate(true)
	var fallback_name := ResearchUnlockRegistry.technology_name(technology_id)
	return {
		"object": fallback_name,
		"story": "这件事还没写进桌上的说明。",
		"condition": "需要先完成左边箭头上的全部科技。",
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
	## 卡面只留识别信息；说明点开检查面板再看。
	var d := story_entry(technology_id)
	return "%s\n\n%s\n%d/%d\n每期 %s" % [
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
	blocks.append({"kind": "section", "label": "说明", "text": str(d.get("story", ""))})
	blocks.append({"kind": "section", "label": "如何解锁", "text": str(d.get("condition", ""))})
	blocks.append({"kind": "section", "label": "做成之后", "text": str(d.get("after", ""))})
	return blocks


static func completion_banner(technology_id: String) -> String:
	var d := story_entry(technology_id)
	return "研究完成「%s」：%s" % [
		str(d.get("object", technology_id)),
		str(d.get("after", "")),
	]


static func progress_banner(technology_id: String, progress: int, required: int) -> String:
	var d := story_entry(technology_id)
	return "研究推进「%s」：%d/%d" % [
		str(d.get("object", technology_id)),
		progress,
		required,
	]
