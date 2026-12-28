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

const FLOOR_TIPS := {
	1: "门厅的潮泥走得慢。先手打掉一只，再处理剩下的。",
	2: "锈径的岔路多，被夹住就用冲刺（1）脱身。",
	3: "镜偶隔着四格放镜片，靠近它会后退。",
	4: "灰烬回廊的魔像每两息才动一次，数着它的呼吸打。",
	5: "守井者只在你靠近井口时醒来。",
	6: "灯芯之主每三回合一圈烛火，站远两步。",
}

const NPCS := {
	"keeper": {
		"name": "守灯人 阿栎",
		"color": "#ffd166",
		"lines": [
			"又有人提着灯下来了。上一盏灯，灭了四十二年。",
			"下面五层各有一道门。门不认钥匙，只认灯。",
			"记住：灯油不是给你喝的，是给灯喝的。",
			"往下走之前，先把这一层的灯影清干净，台阶才会亮。",
			"灯罩（3 号技能）能挡一次，别省。",
			"灯芯亮一下，你的力气就回来一点。地上那些小光点都是。",
			"如果你看见一个孩子在灰里玩，别怕。她不会伤你。",
			"去吧。灯在你手里，比在我手里亮。",
		],
	},
	"scavenger": {
		"name": "拾荒的瘸子",
		"color": "#b38b5d",
		"lines": [
			"别碰墙上的锈，会咬人。",
			"我在这里捡了半辈子，没见过有人真正下到第六层。",
			"要是你回来了，替我把这句话带上去：灯还在。",
			"锈卒的甲硬，打它要两下。铁片（锐片）能让你少打一下。",
			"地上那些菱形，吃掉比留着强。药水别等到残血才喝。",
			"这层的台阶在右下角。清完怪再去。",
			"我曾经也提过灯。后来灯不要我了。",
		],
	},
	"mirror_guest": {
		"name": "镜中客",
		"color": "#c7a6ff",
		"lines": [
			"你看我，我看你。谁先眨眼？",
			"镜子里的东西不会骗人——它们只是把话反过来讲。",
			"朝右走三格，再往下。别回头，回头你会看见自己。",
			"镜偶打不中背过身去的人。可你背着身，又看不见路。",
			"那些箱子，一半会呼吸。先用灯照一照。",
			"镜厅的灯最亮。亮到你看不清自己的脸。",
			"你要下去，就得先承认：上面的你，已经留在这里了。",
		],
	},
	"ash_child": {
		"name": "灰烬里的孩子",
		"color": "#ff9c6e",
		"lines": [
			"这里以前是热的，现在也是。",
			"魔像走得慢，可是它不会停。",
			"嘘——它们听见你说话了。",
			"地毯上的刺会扎人。踩到之前，先看影子。",
			"火瓶扔出去会烧一片。烧着的怪会自己掉血。",
			"别在这里待太久，回廊会记住你的脚步声。",
			"如果你到了井边，替我看一眼井里有没有灯。",
		],
	},
	"well_speaker": {
		"name": "静井人",
		"color": "#8fd3ff",
		"lines": [
			"井底没有水。只有一盏灯。",
			"守井者只会在你靠近井的时候醒来。",
			"你听见的那声，不是回声。",
			"井壁上的哨兵只在暗处动。照明（4 号技能）能照出它们。",
			"灯影打到一半会逃，逃两回合还会回来。",
			"别把灯举太高。井口上面的人，会顺着光找下来。",
			"再往下就是王座了。那里很静，静得能听见灯芯响。",
		],
	},
	"wick_echo": {
		"name": "灯芯残影",
		"color": "#ffd166",
		"lines": [
			"你终于来了。",
			"这盏灯，本来就是我的一部分。",
			"来吧，让我看看它在你手里能亮多久。",
			"它每三回合会喷一圈火。站远两步，数着它。",
			"动手之前，把药水喝完。我不想赢得太容易。",
			"灯灭了，就什么都没留下。",
			"——除非你走回去。",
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

const HELP_LINES := [
	"WASD / 方向键：移动或攻击相邻的敌人",
	"空格：原地等待（回复 1 点能量）",
	"E：与身边的 NPC 交谈",
	"1-4：技能（1 冲刺 / 2 灯爆 / 3 灯罩 / 4 照明）",
	"I：背包（数字键 1-9 使用消耗品）",
	"C：残卷（已解锁的背景文本）",
	"Esc：暂停菜单（保存 / 返回标题）",
]

static func npc(npc_id: String) -> Dictionary:
	return NPCS.get(npc_id, {})

static func npc_name(npc_id: String) -> String:
	return String(NPCS.get(npc_id, {}).get("name", npc_id))

static func floor_intro(floor_index: int) -> Array:
	return FLOOR_INTRO.get(floor_index, [])

static func floor_tip(floor_index: int) -> String:
	return String(FLOOR_TIPS.get(floor_index, ""))

static func npc_lines(npc_id: String) -> Array:
	return NPCS.get(npc_id, {}).get("lines", [])

static func help_lines() -> Array:
	return HELP_LINES
