class_name BanquetData
extends RefCounted

## One short level, three waves. The ratio stays 2 : 1 : 2; the guest count
## doubles and triples, then the meat is replaced by mushrooms for the duke.
## Small counts keep the physical act of plating quick (5 -> 10 -> 15 items).

const BREAD := "bread"
const MEAT := "meat"
const GRAPES := "grapes"
const MUSHROOM := "mushroom"


static func waves() -> Array[Dictionary]:
	var list: Array[Dictionary] = []

	list.append({
		"title": "첫 번째 상",
		"guests": 4,
		"base": 4,
		"ids": PackedStringArray([BREAD, MEAT, GRAPES]),
		"names": PackedStringArray(["빵", "고기", "포도"]),
		"icons": PackedStringArray([
			"res://assets/art/food/bread.png",
			"res://assets/art/food/meat.png",
			"res://assets/art/food/grapes.png",
		]),
		"parts": PackedInt32Array([2, 1, 2]),
		"caps": PackedInt32Array([4, 3, 4]),
		"guest_key": "king",
		"guest_name": "왕 아르투르",
		"note": "4인분 그대로 한 상을 차려요.",
		"intro": "손님 4명. 조리법 그대로 한 상을 차리면 돼요.",
		"tip": "4인분이면 이 조리법 그대로예요.",
		"bottom_out": "빵 2, 고기 1, 포도 2",
		"success": "딱 맞는 한 상이야!",
		"fail": "손님이 접시를 들여다봐요.",
	})

	list.append({
		"title": "두 번째 상",
		"guests": 8,
		"base": 4,
		"ids": PackedStringArray([BREAD, MEAT, GRAPES]),
		"names": PackedStringArray(["빵", "고기", "포도"]),
		"icons": PackedStringArray([
			"res://assets/art/food/bread.png",
			"res://assets/art/food/meat.png",
			"res://assets/art/food/grapes.png",
		]),
		"parts": PackedInt32Array([2, 1, 2]),
		"caps": PackedInt32Array([6, 4, 6]),
		"guest_key": "king",
		"guest_name": "왕 아르투르",
		"note": "손님이 두 배! 재료도 두 배로 늘려요.",
		"intro": "손님이 8명이에요. 4인분의 두 배로 차려 볼까요?",
		"tip": "8명은 4명의 두 배예요. 빵도 두 배!",
		"bottom_out": "빵 4, 고기 2, 포도 4",
		"success": "두 배로 차려도 같은 맛이야!",
		"fail": "손님이 고개를 갸웃해요.",
	})

	list.append({
		"title": "세 번째 상",
		"guests": 12,
		"base": 4,
		"ids": PackedStringArray([BREAD, MUSHROOM, GRAPES]),
		"names": PackedStringArray(["빵", "버섯", "포도"]),
		"icons": PackedStringArray([
			"res://assets/art/food/bread.png",
			"res://assets/art/food/mushroom.png",
			"res://assets/art/food/grapes.png",
		]),
		"parts": PackedInt32Array([2, 1, 2]),
		"caps": PackedInt32Array([8, 5, 8]),
		"guest_key": "elf",
		"guest_name": "공작 엘린",
		"note": "공작은 고기를 먹지 않아요. 버섯으로 차려요.",
		"intro": "손님이 12명! 공작은 고기 대신 버섯을 먹어요.",
		"tip": "12명은 4명의 세 배예요. 버섯도 세 배!",
		"bottom_out": "빵 6, 버섯 3, 포도 6",
		"success": "공작이 미소 지었어요!",
		"fail": "공작이 조용히 접시를 밀어냈어요.",
	})

	return list


static func make_recipe(wave: Dictionary) -> BanquetRecipe:
	var parts: PackedInt32Array = wave["parts"]
	var ids: PackedStringArray = wave["ids"]
	var names: PackedStringArray = wave["names"]
	return BanquetRecipe.new(parts, int(wave["base"]), ids, names)
