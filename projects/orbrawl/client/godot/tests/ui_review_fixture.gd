extends RefCounted

# Visual-only sample data for layout review. Nothing in this file is loaded by
# the normal game flow or written to ProfileStore.
func build() -> Dictionary:
	var sword := {
		"name": "새벽의 검", "kind": "weapon", "rarity": "전설", "icon": "weapon_swords",
		"stats": "ATK +12", "equipped_stats": "ATK  68", "effect": "회전 공격이 적을 연속 타격합니다."
	}
	var cuirass := {
		"name": "숲의 수호갑", "kind": "armor", "rarity": "영웅", "icon": "armor-breastplate",
		"stats": "HP +84", "equipped_stats": "HP  545", "effect": "생명력 증가 효과를 제공합니다."
	}
	var ring_a := {
		"name": "별빛 반지", "kind": "ring", "rarity": "희귀", "icon": "equipment-ring",
		"stats": "ATK +6 · DEF +3", "equipped_stats": "ATK  68 · DEF  27", "effect": "낮은 등급의 기본 효과가 해금됩니다."
	}
	var ring_b := {
		"name": "월광 반지", "kind": "ring", "rarity": "전설", "icon": "equipment-ring",
		"stats": "ATK +9 · DEF +5", "equipped_stats": "ATK  68 · DEF  27", "effect": "반지 슬롯의 개별 능력치 예시입니다."
	}
	var charm_a := {
		"name": "새벽 목걸이", "kind": "charm", "rarity": "영웅", "icon": "equipment-amulet",
		"stats": "HP +48 · DEF +4", "equipped_stats": "HP  545 · DEF  27", "effect": "장신구 슬롯의 개별 능력치 예시입니다."
	}
	var charm_b := {
		"name": "초록 수정", "kind": "charm", "rarity": "희귀", "icon": "equipment-amulet",
		"stats": "HP +32 · DEF +3", "equipped_stats": "HP  545 · DEF  27", "effect": "장신구 슬롯의 개별 능력치 예시입니다."
	}
	return {
		"shop": {
			"chests": [
				{"name": "정예 장비 상자", "rarity": "희귀", "icon": "reward_chest_blue", "description": "장비 보상 구성 미리보기", "contents": "무기 · 방어구 · 장신구", "price": "열쇠 ×1", "preview": [{"icon": "weapon_swords", "label": "무기"}, {"icon": "armor-breastplate", "label": "방어구"}, {"icon": "equipment-amulet", "label": "장신구"}]},
				{"name": "영웅 장비 상자", "rarity": "영웅", "icon": "reward_chest_purple", "description": "상위 등급 보상 구성 미리보기", "contents": "영웅 · 전설 등급 장비", "price": "열쇠 ×10", "preview": [{"icon": "reward_chest_purple", "label": "영웅"}, {"icon": "reward_chest_gold", "label": "전설"}]}
			],
			"recommended": [
				{"name": "초록의 기사 보급", "rarity": "전설", "icon": "offer_bundle", "description": "추천 상품 카드 구성 예시", "contents": "골드 · 성장 재료", "price": "수정 900"}
			],
			"gems": [
				{"name": "수정 꾸러미", "rarity": "영웅", "icon": "currency_gem", "description": "보석 상품 정보 카드 예시", "contents": "수정 80개", "price": "가격 샘플"}
			],
			"packages": [
				{"name": "초심자 보급", "rarity": "전설", "icon": "gift_parcel", "description": "묶음 상품 정보 카드 예시", "contents": "수정 · 장비 상자", "price": "가격 샘플"}
			],
			"chest_result": {
				"title": "장비 상자 결과", "subtitle": "획득 아이템 화면 구성 예시",
				"items": [
					{"name": "새벽의 검", "rarity": "전설", "icon": "weapon_swords"},
					{"name": "숲의 수호갑", "rarity": "영웅", "icon": "armor-breastplate"},
					{"name": "별빛 반지", "rarity": "희귀", "icon": "equipment-ring"}
				]
			}
		},
		"gear": {
			"slots": {
				"weapon": sword, "armor": cuirass, "ring_1": ring_a, "ring_2": ring_b, "charm_1": charm_a, "charm_2": charm_b
			},
			"inventory": [
				sword, cuirass, ring_a, ring_b, charm_a, charm_b
			]
		},
		"adventure": {
			"dungeons": [
				{"id": "gold", "name": "황금 광맥", "type": "골드 던전", "icon": "currency_coin", "art": "gold-vein.png", "frame": "legendary", "copy": "황금 파수꾼과 맞서 보상을 획득하세요.", "reward": "주요 보상 · 골드"},
				{"id": "materials", "name": "수정 동굴", "type": "강화 재료 던전", "icon": "currency_parts", "art": "crystal-grotto.png", "frame": "rare", "copy": "수정이 자라는 동굴에서 재료를 찾으세요.", "reward": "주요 보상 · 성장 재료"},
				{"id": "boss", "name": "거대 수호자", "type": "보스 도전", "icon": "weapon_swords", "art": "guardian-arena.png", "frame": "epic", "copy": "적의 공격을 읽고 정면으로 맞서세요.", "reward": "주요 보상 · 보스 전리품"},
				{"id": "tower", "name": "고대의 탑", "type": "장기 도전", "icon": "shortcut_adventure", "art": "ancient-tower.png", "frame": "rare", "copy": "층마다 이어지는 교전을 확인하세요.", "reward": "주요 보상 · 층별 보상"}
			]
		},
		"growth": {
			"progress": 0.58,
			"stats": [
				{"level": 6, "increase": 8, "next": 76, "cost": 1200, "frame": "legendary"},
				{"level": 5, "increase": 4, "next": 31, "cost": 900, "frame": "rare"},
				{"level": 7, "increase": 25, "next": 570, "cost": 1500, "frame": "epic"}
			],
			"milestones": [
				{"label": "1단계", "progress": 0.20, "icon": "reward_chest_blue"},
				{"label": "2단계", "progress": 0.45, "icon": "reward_chest_purple"},
				{"label": "3단계", "progress": 0.75, "icon": "reward_chest_gold"},
				{"label": "4단계", "progress": 1.00, "icon": "gift_parcel"}
			]
		}
	}
