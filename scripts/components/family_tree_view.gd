class_name FamilyTreeView
extends Control

var links: Array = []
var centers: Dictionary = {}
var families: Array = []
var anchors: Dictionary = {}
var edge_meta: Dictionary = {}
var gene_contributions: Array = []
var editor_dot_points: Array = []
var editor_highlight := false
var editor_preview_active := false
var editor_preview_from := Vector2.ZERO
var editor_preview_to := Vector2.ZERO
var editor_family_guides: Array = []
var editor_child_preview_active := false
var editor_child_preview_from := Vector2.ZERO
var editor_child_preview_to := Vector2.ZERO
var evolution_segments: Array = []
var evolution_dots: Array = []
var evolution_active := false

func set_graph(graph_links: Array, graph_centers: Dictionary, graph_families: Array = [], graph_anchors: Dictionary = {}, graph_edge_meta: Dictionary = {}, graph_gene_contributions: Array = []) -> void:
	links = graph_links.duplicate(true)
	centers = graph_centers.duplicate(true)
	families = graph_families.duplicate(true)
	anchors = graph_anchors.duplicate(true)
	edge_meta = graph_edge_meta.duplicate(true)
	gene_contributions = graph_gene_contributions.duplicate(true)
	queue_redraw()

func set_editor_overlay(
	dot_points: Array,
	highlight: bool,
	preview_active: bool,
	preview_from: Vector2,
	preview_to: Vector2,
	family_guides: Array,
	child_preview_active: bool,
	child_preview_from: Vector2,
	child_preview_to: Vector2
) -> void:
	editor_dot_points = dot_points.duplicate(true)
	editor_highlight = highlight
	editor_preview_active = preview_active
	editor_preview_from = preview_from
	editor_preview_to = preview_to
	editor_family_guides = family_guides.duplicate(true)
	editor_child_preview_active = child_preview_active
	editor_child_preview_from = child_preview_from
	editor_child_preview_to = child_preview_to
	queue_redraw()

func set_evolution_overlay(segments: Array, dots: Array, active: bool) -> void:
	evolution_segments = segments.duplicate(true)
	evolution_dots = dots.duplicate(true)
	evolution_active = active
	queue_redraw()

func _draw_editor_overlay() -> void:
	for pt_item in editor_dot_points:
		var pt := pt_item as Vector2
		if editor_highlight:
			draw_circle(pt, 18.0, Color(1.0, 1.0, 1.0, 0.24))
		draw_circle(pt, 12.0, Color(0.96, 0.97, 1.0, 0.99))
	for guide_item in editor_family_guides:
		var guide := guide_item as Dictionary
		var has_children := bool(guide.get("has_children", false))
		var couple_left := guide.get("couple_left", Vector2.ZERO) as Vector2
		var couple_right := guide.get("couple_right", Vector2.ZERO) as Vector2
		if not has_children and (couple_left != Vector2.ZERO or couple_right != Vector2.ZERO):
			var ccol := Color(0.86, 0.90, 0.99, 0.96)
			draw_line(couple_left, couple_right, ccol, 2.0, true)
		if not bool(guide.get("show_sib", true)):
			continue
		var x1 := float(guide.get("x1", 0.0))
		var x2 := float(guide.get("x2", 0.0))
		var y := float(guide.get("y", 0.0))
		var parent_mid := guide.get("parent_mid", Vector2.ZERO) as Vector2
		var left_used := bool(guide.get("left_used", false))
		var right_used := bool(guide.get("right_used", false))
		var existing_x1 := float(guide.get("existing_x1", parent_mid.x))
		var existing_x2 := float(guide.get("existing_x2", parent_mid.x))
		var guide_col := Color(0.86, 0.90, 0.99, 0.92)
		if has_children:
			draw_line(Vector2(x1, y), Vector2(existing_x1, y), guide_col, 2.0, true)
			draw_line(Vector2(existing_x2, y), Vector2(x2, y), guide_col, 2.0, true)
		else:
			draw_line(parent_mid, Vector2(parent_mid.x, y), guide_col, 2.0, true)
			draw_line(Vector2(x1, y), Vector2(x2, y), guide_col, 2.0, true)
		if not left_used:
			draw_circle(Vector2(x1, y), 12.0, Color(0.96, 0.97, 1.0, 0.99))
		if not right_used:
			draw_circle(Vector2(x2, y), 12.0, Color(0.96, 0.97, 1.0, 0.99))
	if editor_preview_active:
		draw_line(editor_preview_from, editor_preview_to, Color(0.95, 0.97, 1.0, 0.9), 2.0, true)
	if editor_child_preview_active:
		draw_line(editor_child_preview_from, editor_child_preview_to, Color(0.95, 0.97, 1.0, 0.9), 2.0, true)

func _anchor(id: String, key: String, fallback: Vector2) -> Vector2:
	if not anchors.has(id):
		return fallback
	var info := anchors[id] as Dictionary
	if not info.has(key):
		return fallback
	return info[key] as Vector2

func _snap_px(v: Vector2) -> Vector2:
	return Vector2(roundf(v.x), roundf(v.y))

func _edge_key(from_id: String, to_id: String) -> String:
	return from_id + "->" + to_id

func _draw_branch_length_label(from_id: String, to_id: String, at_pos: Vector2) -> void:
	var key := _edge_key(from_id, to_id)
	if not edge_meta.has(key):
		return
	var meta := edge_meta[key] as Dictionary
	if not bool(meta.get("show_length", false)):
		return
	var txt := str(meta.get("length_text", "")).strip_edges()
	if txt.is_empty():
		return
	var font := get_theme_default_font()
	if font == null:
		return
	var font_size := maxi(32, get_theme_default_font_size() * 2)
	var text_w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, at_pos + Vector2(-text_w * 0.5, -6.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.58, 0.76, 0.98, 0.98))

func _draw_arrow_line(start: Vector2, end: Vector2, col: Color, width: float) -> void:
	draw_line(start, end, col, width, true)
	var dir := (end - start).normalized()
	if dir.length() < 0.001:
		return
	var normal := Vector2(-dir.y, dir.x)
	var arrow_len := 18.0
	var arrow_w := 9.0
	draw_colored_polygon(PackedVector2Array([
		end,
		end - dir * arrow_len + normal * arrow_w,
		end - dir * arrow_len - normal * arrow_w,
	]), col)

func _draw_rotated_label(text: String, center: Vector2, angle: float, color: Color) -> void:
	var font := get_theme_default_font()
	if font == null or text.strip_edges().is_empty():
		return
	var font_size := maxi(24, get_theme_default_font_size() + 6)
	var label_angle := angle
	if label_angle > PI * 0.5 or label_angle < -PI * 0.5:
		label_angle += PI
	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	draw_set_transform(center, label_angle, Vector2.ONE)
	draw_string(font, Vector2(-text_size.x * 0.5, -8.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _format_share_text(raw_value: Variant) -> String:
	var share := float(raw_value)
	if share <= 1.0:
		share *= 100.0
	if absf(share - roundf(share)) < 0.05:
		return "%d%%" % roundi(share)
	return "%.1f%%" % share

func _draw_gene_contributions() -> void:
	if gene_contributions.is_empty():
		return
	var grouped: Dictionary = {}
	for item in gene_contributions:
		var contribution := item as Dictionary
		var from_id := str(contribution.get("from", ""))
		var to_id := str(contribution.get("to", ""))
		if from_id.is_empty() or to_id.is_empty() or not centers.has(from_id) or not centers.has(to_id):
			continue
		if not grouped.has(to_id):
			grouped[to_id] = []
		var arr := grouped[to_id] as Array
		arr.append(contribution)
		grouped[to_id] = arr
	for child_key in grouped.keys():
		var child_id := str(child_key)
		var arr := grouped[child_id] as Array
		arr.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var ac := _anchor(str(a.get("from", "")), "center", centers[str(a.get("from", ""))] as Vector2)
			var bc := _anchor(str(b.get("from", "")), "center", centers[str(b.get("from", ""))] as Vector2)
			return ac.x < bc.x
		)
		var count := arr.size()
		var child_center := _anchor(child_id, "center", centers[child_id] as Vector2)
		var child_top := _anchor(child_id, "top", child_center)
		var child_left := _anchor(child_id, "left", child_center)
		var child_right := _anchor(child_id, "right", child_center)
		var target_span := maxf(70.0, absf(child_right.x - child_left.x) - 28.0)
		for i in range(count):
			var contribution := arr[i] as Dictionary
			var parent_id := str(contribution.get("from", ""))
			var parent_center := _anchor(parent_id, "center", centers[parent_id] as Vector2)
			var start := _anchor(parent_id, "bottom", parent_center)
			if absf(parent_center.y - child_center.y) < 70.0:
				start = _anchor(parent_id, "right" if parent_center.x <= child_center.x else "left", parent_center)
			var t := 0.5 if count <= 1 else float(i) / float(count - 1)
			var target := child_top + Vector2((t - 0.5) * target_span, 0.0)
			var col := Color(1.0, 0.78, 0.30, 0.98)
			_draw_arrow_line(start, target, col, 3.0)
			var dir := (target - start).normalized()
			var normal := Vector2(-dir.y, dir.x)
			var label_text := str(contribution.get("label", ""))
			if label_text.is_empty():
				label_text = _format_share_text(contribution.get("share", 0.0))
			var label_pos := start.lerp(target, 0.56) + normal * 13.0
			_draw_rotated_label(label_text, label_pos, (target - start).angle(), Color(1.0, 0.88, 0.50, 1.0))

func _draw() -> void:
	var line_col := Color(0.72, 0.78, 0.88, 0.9)
	if evolution_active:
		for seg_item in evolution_segments:
			var seg := seg_item as Dictionary
			var a := seg.get("a", Vector2.ZERO) as Vector2
			var b := seg.get("b", Vector2.ZERO) as Vector2
			draw_line(a, b, line_col, 2.0, true)
			if bool(seg.get("show", false)):
				var txt := str(seg.get("label", "")).strip_edges()
				if not txt.is_empty():
					var font := get_theme_default_font()
					if font != null:
						var font_size := maxi(32, get_theme_default_font_size() * 2)
						var text_w := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
						var mid := (a + b) * 0.5
						draw_string(font, mid + Vector2(-text_w * 0.5, -6.0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.58, 0.76, 0.98, 0.98))
		for dot_item in evolution_dots:
			var pt := dot_item as Vector2
			draw_circle(pt, 12.0, Color(0.96, 0.97, 1.0, 0.99))
		return
	if not families.is_empty():
		for fam_item in families:
			var fam := fam_item as Dictionary
			var father_id := str(fam.get("father", ""))
			var mother_id := str(fam.get("mother", ""))
			var children := fam.get("children", []) as Array
			var has_father := not father_id.is_empty() and centers.has(father_id)
			var has_mother := not mother_id.is_empty() and centers.has(mother_id)
			if not has_father and not has_mother:
				continue
			var parent_mid := Vector2.ZERO
			if has_father and has_mother:
				var father_center := _anchor(father_id, "center", centers[father_id] as Vector2)
				var mother_center := _anchor(mother_id, "center", centers[mother_id] as Vector2)
				var left_id := father_id
				var right_id := mother_id
				if father_center.x > mother_center.x:
					left_id = mother_id
					right_id = father_id
				var couple_left := _anchor(left_id, "right", centers[left_id] as Vector2)
				var couple_right := _anchor(right_id, "left", centers[right_id] as Vector2)
				draw_line(couple_left, couple_right, line_col, 2.0, true)
				parent_mid = (couple_left + couple_right) * 0.5
			elif has_father:
				parent_mid = _anchor(father_id, "bottom", centers[father_id] as Vector2)
			else:
				parent_mid = _anchor(mother_id, "bottom", centers[mother_id] as Vector2)
			if children.is_empty():
				continue
			var child_tops: Array[Vector2] = []
			for child_item in children:
				var child_id := str(child_item)
				if not centers.has(child_id):
					continue
				child_tops.append(_anchor(child_id, "top", centers[child_id] as Vector2))
			if child_tops.is_empty():
				continue
			var sib_y := float(fam.get("sibling_y", parent_mid.y + 142.0))
			var min_x := child_tops[0].x
			var max_x := child_tops[0].x
			for pt in child_tops:
				min_x = minf(min_x, pt.x)
				max_x = maxf(max_x, pt.x)
			min_x = minf(min_x, parent_mid.x)
			max_x = maxf(max_x, parent_mid.x)
			draw_line(parent_mid, Vector2(parent_mid.x, sib_y), line_col, 2.0, true)
			draw_line(Vector2(min_x, sib_y), Vector2(max_x, sib_y), line_col, 2.0, true)
			for pt in child_tops:
				draw_line(Vector2(pt.x, sib_y), pt, line_col, 2.0, true)
		for id_key in anchors.keys():
			var id := str(id_key)
			if not centers.has(id):
				continue
			var left_pt := _anchor(id, "left", centers[id] as Vector2)
			var right_pt := _anchor(id, "right", centers[id] as Vector2)
			draw_circle(left_pt, 8.0, Color(0.96, 0.97, 1.0, 0.98))
			draw_circle(right_pt, 8.0, Color(0.96, 0.97, 1.0, 0.98))
		_draw_gene_contributions()
		_draw_editor_overlay()
		return
	if not links.is_empty():
		var children_by_parent: Dictionary = {}
		for item in links:
			var link := item as Dictionary
			var from_id := str(link.get("from", ""))
			var to_id := str(link.get("to", ""))
			if from_id.is_empty() or to_id.is_empty() or not centers.has(from_id) or not centers.has(to_id):
				continue
			if not children_by_parent.has(from_id):
				children_by_parent[from_id] = []
			var arr := children_by_parent[from_id] as Array
			arr.append(to_id)
			children_by_parent[from_id] = arr
		var parents: Array[String] = []
		for key in children_by_parent.keys():
			parents.append(str(key))
		parents.sort_custom(func(a: String, b: String) -> bool:
			var ac := _anchor(a, "center", centers[a] as Vector2)
			var bc := _anchor(b, "center", centers[b] as Vector2)
			if absf(ac.x - bc.x) < 0.001:
				return ac.y < bc.y
			return ac.x < bc.x
		)
		for parent_id in parents:
			var children := (children_by_parent[parent_id] as Array).duplicate()
			if children.is_empty():
				continue
			children.sort_custom(func(a: String, b: String) -> bool:
				var ay := (_anchor(a, "left", centers[a] as Vector2)).y
				var by := (_anchor(b, "left", centers[b] as Vector2)).y
				return ay < by
			)
			var parent_right := _anchor(parent_id, "right", centers[parent_id] as Vector2)
			var parent_center := _anchor(parent_id, "center", centers[parent_id] as Vector2)
			var min_child_x := INF
			var min_child_y := INF
			var max_child_y := -INF
			for child_item in children:
				var cid := str(child_item)
				var c_left := _anchor(cid, "left", centers[cid] as Vector2)
				min_child_x = minf(min_child_x, c_left.x)
				min_child_y = minf(min_child_y, c_left.y)
				max_child_y = maxf(max_child_y, c_left.y)
			var branch_x := parent_right.x + maxf(18.0, (min_child_x - parent_right.x) * 0.35)
			branch_x = minf(branch_x, min_child_x - 12.0)
			if branch_x < parent_right.x + 8.0:
				branch_x = parent_right.x + 8.0
			var pr := _snap_px(parent_right)
			var pj := _snap_px(Vector2(branch_x, parent_center.y))
			var seam_pad := 2.0
			draw_line(pr, Vector2(pj.x + seam_pad, pj.y), line_col, 2.0, false)
			if children.size() > 1 or absf(parent_center.y - min_child_y) > 0.5 or absf(parent_center.y - max_child_y) > 0.5:
				var pv1 := _snap_px(Vector2(branch_x, minf(parent_center.y, min_child_y)))
				var pv2 := _snap_px(Vector2(branch_x, maxf(parent_center.y, max_child_y)))
				draw_line(pv1, pv2, line_col, 2.0, false)
			for child_item in children:
				var cid := str(child_item)
				var c_left := _anchor(cid, "left", centers[cid] as Vector2)
				var ph := _snap_px(Vector2(branch_x, c_left.y))
				var pl := _snap_px(c_left)
				draw_line(Vector2(ph.x - seam_pad, ph.y), pl, line_col, 2.0, false)
				_draw_branch_length_label(parent_id, cid, Vector2((ph.x + pl.x) * 0.5, pl.y))
		_draw_gene_contributions()
		_draw_editor_overlay()
		return
	for item in links:
		var link := item as Dictionary
		var from_id := str(link.get("from", ""))
		var to_id := str(link.get("to", ""))
		if not centers.has(from_id) or not centers.has(to_id):
			continue
		var from_pt := centers[from_id] as Vector2
		var to_pt := centers[to_id] as Vector2
		var mid_y := lerpf(from_pt.y, to_pt.y, 0.5)
		var p1 := from_pt
		var p2 := Vector2(from_pt.x, mid_y)
		var p3 := Vector2(to_pt.x, mid_y)
		var p4 := to_pt
		draw_line(p1, p2, line_col, 2.0, true)
		draw_line(p2, p3, line_col, 2.0, true)
		draw_line(p3, p4, line_col, 2.0, true)
	_draw_gene_contributions()
	_draw_editor_overlay()
