class_name SurveyData
extends RefCounted

## Five wills on one 12 x 10 estate (120 tiles). The fractions are chosen so
## every target is a whole number of tiles. The will card shows the fractions;
## the player computes the tile counts.

const COLS := 12
const ROWS := 10
const TILE := 64
const TOTAL := COLS * ROWS
const STARS_PER_WILL := 3

const HOUSE_RED := Color("#C84B4B")
const HOUSE_GREEN := Color("#5B8C5A")
const HOUSE_BLUE := Color("#4E6F9B")
const HOUSE_YELLOW := Color("#D9A441")


static func levels() -> Array[Dictionary]:
	var result: Array[Dictionary] = []

	result.append({
		"title": "첫 번째 유언",
		"intro": "영주가 세상을 떠났습니다. 유언장의 분수대로 네 가문의 땅을 나눠 주세요.",
		"tip": "전체 120칸의 1/2은 60칸이에요. 붉은 가문 몫부터 60칸으로 나눠 보세요.",
		"hint2": "남은 60칸의 1/2은 30칸. 초록 가문 몫이에요.",
		"bottom_out": "붉은 60 · 초록 30 · 파랑 15 · 노랑 15. 집이 자기 땅 안에 있는지 확인해요.",
		"river": {},
		"heirs": [
			_heir("red", "세라", "붉은 가문", HOUSE_RED, "res://assets/art/characters/red.png", "res://assets/art/houses/red.png", Vector2i(2, 1), "전체의 1/2", "of_total", 1, 2),
			_heir("green", "엘린", "초록 가문", HOUSE_GREEN, "res://assets/art/characters/green.png", "res://assets/art/houses/green.png", Vector2i(7, 1), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("blue", "로한", "푸른 가문", HOUSE_BLUE, "res://assets/art/characters/blue.png", "res://assets/art/houses/blue.png", Vector2i(7, 6), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("yellow", "아르투르", "왕실", HOUSE_YELLOW, "res://assets/art/characters/yellow.png", "res://assets/art/houses/yellow.png", Vector2i(10, 6), "나머지", "remainder", 0, 1),
		],
	})

	result.append({
		"title": "두 번째 유언",
		"intro": "강이 영지를 가로지릅니다. 다리로만 건널 수 있어요.",
		"tip": "강은 다리로만 건널 수 있어요. 붉은 가문의 60칸은 다리를 건너야 해요.",
		"hint2": "남은 60칸의 1/2은 30칸. 초록 가문 몫이에요.",
		"bottom_out": "붉은 60 · 초록 30 · 파랑 15 · 노랑 15. 다리는 한 칸뿐이에요.",
		"river": {"x": 6, "bridge_y": 4},
		"heirs": [
			_heir("red", "세라", "붉은 가문", HOUSE_RED, "res://assets/art/characters/red.png", "res://assets/art/houses/red.png", Vector2i(1, 1), "전체의 1/2", "of_total", 1, 2),
			_heir("green", "엘린", "초록 가문", HOUSE_GREEN, "res://assets/art/characters/green.png", "res://assets/art/houses/green.png", Vector2i(10, 1), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("blue", "로한", "푸른 가문", HOUSE_BLUE, "res://assets/art/characters/blue.png", "res://assets/art/houses/blue.png", Vector2i(7, 6), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("yellow", "아르투르", "왕실", HOUSE_YELLOW, "res://assets/art/characters/yellow.png", "res://assets/art/houses/yellow.png", Vector2i(1, 6), "나머지", "remainder", 0, 1),
		],
	})

	result.append({
		"title": "세 번째 유언",
		"intro": "이번 유언은 '남은 땅의 3/5'을 말합니다. 앞 순서부터 차근차근 계산하세요.",
		"tip": "전체의 1/2은 60칸. 남은 60칸의 3/5은 36칸이에요.",
		"hint2": "이제 남은 24칸의 1/2은 12칸. 마지막 왕실도 12칸이에요.",
		"bottom_out": "붉은 60 · 초록 36 · 파랑 12 · 노랑 12. 남은 땅을 꼭 확인하세요.",
		"river": {},
		"heirs": [
			_heir("red", "세라", "붉은 가문", HOUSE_RED, "res://assets/art/characters/red.png", "res://assets/art/houses/red.png", Vector2i(1, 1), "전체의 1/2", "of_total", 1, 2),
			_heir("green", "엘린", "초록 가문", HOUSE_GREEN, "res://assets/art/characters/green.png", "res://assets/art/houses/green.png", Vector2i(8, 1), "남은 땅의 3/5", "of_remaining", 3, 5),
			_heir("blue", "로한", "푸른 가문", HOUSE_BLUE, "res://assets/art/characters/blue.png", "res://assets/art/houses/blue.png", Vector2i(10, 7), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("yellow", "아르투르", "왕실", HOUSE_YELLOW, "res://assets/art/characters/yellow.png", "res://assets/art/houses/yellow.png", Vector2i(7, 7), "나머지", "remainder", 0, 1),
		],
	})

	result.append({
		"title": "네 번째 유언",
		"intro": "전체의 1/3을 먼저 떼어 줍니다. 이번에는 1/3을 계산해 보세요.",
		"tip": "전체 120칸의 1/3은 40칸이에요. 붉은 가문 몫부터 40칸으로 나눠 보세요.",
		"hint2": "남은 80칸의 1/2은 40칸. 초록 가문 몫이에요. 남은 40칸은 반으로 나눕니다.",
		"bottom_out": "붉은 40 · 초록 40 · 파랑 20 · 노랑 20. 전체의 1/3은 40칸이에요.",
		"river": {},
		"heirs": [
			_heir("red", "세라", "붉은 가문", HOUSE_RED, "res://assets/art/characters/red.png", "res://assets/art/houses/red.png", Vector2i(0, 1), "전체의 1/3", "of_total", 1, 3),
			_heir("green", "엘린", "초록 가문", HOUSE_GREEN, "res://assets/art/characters/green.png", "res://assets/art/houses/green.png", Vector2i(5, 1), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("blue", "로한", "푸른 가문", HOUSE_BLUE, "res://assets/art/characters/blue.png", "res://assets/art/houses/blue.png", Vector2i(9, 1), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("yellow", "아르투르", "왕실", HOUSE_YELLOW, "res://assets/art/characters/yellow.png", "res://assets/art/houses/yellow.png", Vector2i(9, 6), "나머지", "remainder", 0, 1),
		],
	})

	result.append({
		"title": "다섯 번째 유언",
		"intro": "전체의 1/6로 시작해, 남은 땅의 반과 3/5을 차례로 나눕니다.",
		"tip": "전체 120칸의 1/6은 20칸이에요. 붉은 가문 몫은 20칸입니다.",
		"hint2": "남은 100칸의 1/2은 50칸. 이제 남은 50칸의 3/5은 30칸이에요.",
		"bottom_out": "붉은 20 · 초록 50 · 파랑 30 · 노랑 20. 1/6과 3/5을 차례로 계산해요.",
		"river": {},
		"heirs": [
			_heir("red", "세라", "붉은 가문", HOUSE_RED, "res://assets/art/characters/red.png", "res://assets/art/houses/red.png", Vector2i(0, 1), "전체의 1/6", "of_total", 1, 6),
			_heir("green", "엘린", "초록 가문", HOUSE_GREEN, "res://assets/art/characters/green.png", "res://assets/art/houses/green.png", Vector2i(3, 1), "남은 땅의 1/2", "of_remaining", 1, 2),
			_heir("blue", "로한", "푸른 가문", HOUSE_BLUE, "res://assets/art/characters/blue.png", "res://assets/art/houses/blue.png", Vector2i(8, 1), "남은 땅의 3/5", "of_remaining", 3, 5),
			_heir("yellow", "아르투르", "왕실", HOUSE_YELLOW, "res://assets/art/characters/yellow.png", "res://assets/art/houses/yellow.png", Vector2i(10, 6), "나머지", "remainder", 0, 1),
		],
	})

	return result


static func max_stars() -> int:
	return levels().size() * STARS_PER_WILL


static func _heir(
	id: String,
	name: String,
	family: String,
	color: Color,
	portrait: String,
	house: String,
	tile: Vector2i,
	clause: String,
	clause_type: String,
	num: int,
	den: int
) -> Dictionary:
	return {
		"id": id,
		"name": name,
		"family": family,
		"color": color,
		"portrait": portrait,
		"house": house,
		"tile": tile,
		"clause": clause,
		"type": clause_type,
		"num": num,
		"den": den,
	}


static func targets(level: Dictionary) -> Dictionary:
	var remaining := TOTAL
	var result: Dictionary = {}
	for heir in level["heirs"]:
		var area := 0
		match str(heir["type"]):
			"of_total":
				area = TOTAL * int(heir["num"]) / int(heir["den"])
			"of_remaining":
				area = remaining * int(heir["num"]) / int(heir["den"])
			_:
				area = remaining
		result[str(heir["id"])] = area
		remaining -= area
	return result


static func target_list(level: Dictionary) -> Array[int]:
	var result: Array[int] = []
	for heir in level["heirs"]:
		result.append(int(targets(level)[str(heir["id"])]))
	return result


static func house_rect(heir: Dictionary) -> Rect2i:
	var tile: Vector2i = heir["tile"]
	return Rect2i(tile, Vector2i(2, 3))


static func river_x(level: Dictionary) -> int:
	var river: Dictionary = level.get("river", {})
	return int(river.get("x", -1))


static func bridge_y(level: Dictionary) -> int:
	var river: Dictionary = level.get("river", {})
	return int(river.get("bridge_y", -1))
