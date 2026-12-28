class_name DialogueData
extends RefCounted

## All authored text lives here: intro, per-floor narration, NPC lines,
## ending and death messages. The dialogue box plays these line by line.

const INTRO := [
	"你继承了祖父的提灯。",
	"灯下有一行小字：越往下，灯越亮，人也越薄。",
	"六层之下，有一样东西一直在等这盏灯。",
]

const FLOOR_INTRO := {
	1: ["第一层 · 潮汐门厅。", "潮气很重。地上的灯油痕一直指向下方。"],
	2: ["第二层 · 锈径。", "铁锈从墙缝里渗出来，像结了痂。"],
	3: ["第三层 · 镜厅。", "每面镜子里的你，都比你先迈一步。"],
	4: ["第四层 · 灰烬回廊。", "地毯是热的。踩上去会响。"],
	5: ["第五层 · 无名井。", "井口没有名字，只有一圈旧脚印。"],
	6: ["第六层 · 灯芯王座。", "灯芯还燃着。有人坐在上面，一直没有起身。"],
}

const NPCS := {
	"keeper": {
		"name": "守灯人 阿栎",
		"color": "#ffd166",
		"lines": [
			"又有人提着灯下来了。上一盏灯，灭了四十二年。",
			"下面五层各有一道门。门不认钥匙，只认灯。",
			"记住：灯油不是给你喝的，是给灯喝的。",
		],
	},
	"scavenger": {
		"name": "拾荒的瘸子",
		"color": "#b38b5d",
		"lines": [
			"别碰墙上的锈，会咬人。",
			"我在这里捡了半辈子，没见过有人真正下到第六层。",
			"要是你回来了，替我把这句话带上去：灯还在。",
		],
	},
	"mirror_guest": {
		"name": "镜中客",
		"color": "#c7a6ff",
		"lines": [
			"你看我，我看你。谁先眨眼？",
			"镜子里的东西不会骗人——它们只是把话反过来讲。",
			"朝右走三格，再往下。别回头，回头你会看见自己。",
		],
	},
	"ash_child": {
		"name": "灰烬里的孩子",
		"color": "#ff9c6e",
		"lines": [
			"这里以前是热的，现在也是。",
			"魔像走得慢，可是它不会停。",
			"嘘——它们听见你说话了。",
		],
	},
	"well_speaker": {
		"name": "静井人",
		"color": "#8fd3ff",
		"lines": [
			"井底没有水。只有一盏灯。",
			"守井者只会在你靠近井的时候醒来。",
			"你听见的那声，不是回声。",
		],
	},
	"wick_echo": {
		"name": "灯芯残影",
		"color": "#ffd166",
		"lines": [
			"你终于来了。",
			"这盏灯，本来就是我的一部分。",
			"来吧，让我看看它在你手里能亮多久。",
		],
	},
}

const ENDING := [
	"灯芯之主倒下的时候，没有声音。",
	"灯芯熄灭了，但灯还亮着。",
	"你提着灯，走回第一层。天快亮了。",
	"—— 灯下六层 · 完 ——",
]

const DEATH := [
	"灯灭了。",
	"提灯滚到一边，火苗闪了最后一下。",
]

const STAIR_LOCKED := "楼梯口被黑暗堵住了。先清掉这一层的灯影。"
const NO_ENERGY := "能量不足。"
const ON_COOLDOWN := "技能还在冷却。"
const NOTHING_HERE := "这里什么也没有。"

const INTERACT_HINTS := {
	"keeper": "按 E 与守灯人交谈",
	"scavenger": "按 E 与拾荒者交谈",
	"mirror_guest": "按 E 与镜中客交谈",
	"ash_child": "按 E 与孩子交谈",
	"well_speaker": "按 E 与静井人交谈",
	"wick_echo": "按 E 与灯芯残影交谈",
}

static func npc(npc_id: String) -> Dictionary:
	return NPCS.get(npc_id, {})

static func npc_name(npc_id: String) -> String:
	return String(NPCS.get(npc_id, {}).get("name", npc_id))

static func floor_intro(floor_index: int) -> Array:
	return FLOOR_INTRO.get(floor_index, [])

static func npc_lines(npc_id: String) -> Array:
	return NPCS.get(npc_id, {}).get("lines", [])
