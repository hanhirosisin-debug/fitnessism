class_name CampaignSpine
extends RefCounted

## 游戏哲学脊柱（兼容旧 stage 索引）。
## 这不是繁衍游戏：玩家从一个会死的身体出发，逐渐发现「我」可能以亲缘、谱系、科技与意识重组。
## 四层意义：身体生存 → 亲缘延续 → 谱系/群体 → 科技与意识边界。
## 桌面是玩家操作面；家谱池是幕后世界。科研是改写边界的研究尝试，不是第五主线。
## 长战役进度以 OpeningCampaignCurriculum 为准；本文件保留阶段文案与兼容 dredge。

const CHAPTER_COUNT := 8

const DESK_LINES := {
	0: "身体会消耗、会老。先让这具身体撑过下一轮。",
	1: "别人开始进入你的盘算：给予近亲，是把利益伸出身体之外。",
	2: "亲缘投资出现了。对方也有自己的利益，不会无条件配合。",
	3: "子代落在桌上。他们不是你，却改变了死亡的算法。",
	4: "只养身体不够时，你会动手研究：改写可见的规则。",
	5: "近交是封闭循环的代价。谱系开始要求你重新算账。",
	6: "新血进来，稀释封闭。群体策略开始压过单一个体。",
	7: "身体终究不够。复制与迁移把「我」的边界推到意识。",
}


const CHAPTERS := {
	0: {"id": "body", "title": "身体", "short": "生存", "detail": "身体生存", "desk_hint": "活下去", "pool_hint": "身体"},
	1: {"id": "kin", "title": "亲缘", "short": "给予", "detail": "亲缘延续", "desk_hint": "【给予】", "pool_hint": "近亲"},
	2: {"id": "invest", "title": "亲缘投资", "short": "生殖", "detail": "基因扩散", "desk_hint": "【生殖】", "pool_hint": "候选"},
	3: {"id": "lineage", "title": "谱系", "short": "子代", "detail": "子代与关系", "desk_hint": "子代", "pool_hint": "亲缘"},
	4: {"id": "research", "title": "研究", "short": "科研", "detail": "改写规则", "desk_hint": "科研", "pool_hint": "适合"},
	5: {"id": "inbreeding", "title": "封闭代价", "short": "近交", "detail": "近交压力", "desk_hint": "近交", "pool_hint": "自身近交"},
	6: {"id": "network", "title": "新血", "short": "外来者", "detail": "群体策略", "desk_hint": "外来者", "pool_hint": "外来者"},
	7: {"id": "consciousness", "title": "意识", "short": "意识", "detail": "边界重组", "desk_hint": "意识", "pool_hint": "供体/受体"},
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
		return "延续已经立住。适合度是评价，不是终点——身体的「1」可以消失。"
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
		return "延续结构已重组"
	if not started:
		return "尚未开始"
	return "第 %d 层 · %s" % [clampi(stage, 0, CHAPTER_COUNT - 1) + 1, title(stage)]


## 核心问句：身体必死时，什么还算「我活下去了」。
static func core_question() -> String:
	return "身体必死时，什么还算「我活下去了」？"
