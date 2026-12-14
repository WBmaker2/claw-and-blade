class_name BanquetRecipe
extends RefCounted

## A recipe is a ratio plus a base serving count. The player must scale the
## ratio to the guest count and place exactly the right number of portions.
##
## parts      e.g. [2, 1, 2]  (bread : meat : grapes)
## base       4 (the ratio above feeds four guests)
## ids/names  stable ids + Korean labels used in feedback
##
## validate() returns a small result dictionary instead of a bool so the UI can
## explain *why* a platter failed. No quiz modal, no hidden answer.

var parts: PackedInt32Array
var base_servings: int
var ids: PackedStringArray
var names: PackedStringArray


func _init(
	p_parts: PackedInt32Array,
	p_base_servings: int,
	p_ids: PackedStringArray,
	p_names: PackedStringArray
) -> void:
	parts = p_parts
	base_servings = p_base_servings
	ids = p_ids
	names = p_names


func total_parts() -> int:
	var total := 0
	for part in parts:
		total += part
	return total


func multiplier_for(servings: int) -> int:
	if base_servings <= 0 or servings <= 0:
		return 0
	if servings % base_servings != 0:
		return -1
	return servings / base_servings


func target_counts(servings: int) -> PackedInt32Array:
	var result := PackedInt32Array()
	var multiplier := multiplier_for(servings)
	if multiplier <= 0:
		return result
	for part in parts:
		result.append(part * multiplier)
	return result


func target_total(servings: int) -> int:
	var multiplier := multiplier_for(servings)
	if multiplier <= 0:
		return 0
	return total_parts() * multiplier


func validate(counts: PackedInt32Array, servings: int) -> Dictionary:
	var target := target_counts(servings)
	var result := {
		"ok": false,
		"code": "",
		"message": "",
		"ratio_ok": false,
		"total_ok": false,
		"target": target,
		"target_total": target_total(servings),
		"total": 0,
		"deltas": PackedInt32Array(),
	}
	if target.is_empty():
		result["code"] = "BAD_SERVINGS"
		result["message"] = "손님 수를 4의 배수로 맞춰 주세요."
		return result
	if counts.size() != parts.size():
		result["code"] = "BAD_COUNT"
		result["message"] = "접시의 재료 수가 맞지 않아요."
		return result

	var total := 0
	for value in counts:
		if value < 0:
			result["code"] = "NEGATIVE"
			result["message"] = "재료는 0개보다 적을 수 없어요."
			return result
		total += value
	result["total"] = total

	var deltas := PackedInt32Array()
	for i in parts.size():
		deltas.append(counts[i] - target[i])
	result["deltas"] = deltas

	var ratio_ok := _ratio_ok(counts, total)
	var total_ok := total == int(result["target_total"])
	result["ratio_ok"] = ratio_ok
	result["total_ok"] = total_ok

	if ratio_ok and total_ok:
		result["ok"] = true
		result["code"] = "OK"
		result["message"] = "완벽한 한 상이에요!"
		return result

	if ratio_ok and not total_ok:
		if total < int(result["target_total"]):
			result["code"] = "AMOUNT_LOW"
			result["message"] = "비율은 맞았어요. 손님 %d명이면 %d개가 필요한데 지금은 %d개예요." % [
				servings, int(result["target_total"]), total
			]
		else:
			result["code"] = "AMOUNT_HIGH"
			result["message"] = "비율은 맞았어요. 그런데 %d개는 너무 많아요. %d명분은 %d개예요." % [
				total, servings, int(result["target_total"])
			]
		return result

	var delta_text := _delta_message(deltas)
	if total_ok:
		result["code"] = "RATIO"
		result["message"] = "양은 딱 맞았어요. " + delta_text
	else:
		result["code"] = "RATIO_AND_AMOUNT"
		result["message"] = "비율이 맞지 않아요. " + delta_text
	return result


func _ratio_ok(counts: PackedInt32Array, total: int) -> bool:
	if total <= 0:
		return false
	for i in parts.size():
		for j in range(i + 1, parts.size()):
			if counts[i] * parts[j] != counts[j] * parts[i]:
				return false
	return true


func _delta_message(deltas: PackedInt32Array) -> String:
	var plus_index := -1
	var minus_index := -1
	for i in deltas.size():
		if deltas[i] > 0 and (plus_index == -1 or deltas[i] > deltas[plus_index]):
			plus_index = i
		if deltas[i] < 0 and (minus_index == -1 or deltas[i] < deltas[minus_index]):
			minus_index = i
	if plus_index >= 0 and minus_index >= 0:
		return "%s%s %d몫 많고, %s%s %d몫 모자라요." % [
			names[plus_index], _subject_particle(names[plus_index]), deltas[plus_index],
			names[minus_index], _subject_particle(names[minus_index]), -deltas[minus_index],
		]
	if plus_index >= 0:
		return "%s%s %d몫 많아요." % [
			names[plus_index], _subject_particle(names[plus_index]), deltas[plus_index]
		]
	if minus_index >= 0:
		return "%s%s %d몫 모자라요." % [
			names[minus_index], _subject_particle(names[minus_index]), -deltas[minus_index]
		]
	return "재료를 다시 세어 보세요."


func _subject_particle(word: String) -> String:
	## 이/가 for ingredient subjects. All ingredient names in this game are Korean.
	if word.is_empty():
		return "이"
	var code := word.unicode_at(word.length() - 1)
	var has_batchim := false
	if code >= 0xAC00 and code <= 0xD7A3:
		has_batchim = (code - 0xAC00) % 28 != 0
	return "이" if has_batchim else "가"


func ratio_text() -> String:
	var chunks := PackedStringArray()
	for part in parts:
		chunks.append(str(part))
	return " : ".join(chunks)


func target_text(servings: int) -> String:
	var target := target_counts(servings)
	if target.is_empty():
		return ""
	var chunks := PackedStringArray()
	for i in target.size():
		chunks.append("%s %d" % [names[i], target[i]])
	return ", ".join(chunks)
