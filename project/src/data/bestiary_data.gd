class_name BestiaryData
extends RefCounted

## 图鉴：每个敌人一条 weakness / tip / lore。

const ENTRIES := {
	"slime": {"weakness": "火（灼烧）", "tip": "先用冲刺贴近再平A", "lore": "潮泥是门厅最常见的住户，被踩扁之后会留下一小滩水。"},
	"bat": {"weakness": "任何技能", "tip": "它一回合动两次，別站着不动", "lore": "岩蝠的骨头很轻，风一大就飞不直。"},
	"crawler": {"weakness": "火（灼烧）", "tip": "被围就用灯爆", "lore": "掘地虫在地下钻出的洞，第二天会自己合上。"},
	"skeleton": {"weakness": "重击（灯爆）", "tip": "它的护甲吃普通攻击，吃了要亏一点", "lore": "锈卒的甲长在骨头上，脱不下来。"},
	"archer": {"weakness": "近身", "tip": "贴脸它会退，用冲刺追", "lore": "镜偶拿镜片当箭，瞄准的时候会先眯眼。"},
	"ghost": {"weakness": "照明（flare）", "tip": "它飘忽不定，别追，等它过来", "lore": "潮灵的形状是从水面倒影里看来的。"},
	"imp": {"weakness": "一击", "tip": "它很快，但三下就能打死", "lore": "灯芯小鬼喜欢在残血时追人，它们闻得到。"},
	"wisp": {"weakness": "远程", "tip": "隔着两格它就出手，靠近一点", "lore": "游灯像有人举着灯走，你看不到那个举灯的人。"},
	"golem": {"weakness": "绕背", "tip": "它每两回合才动一次，数着它的呼吸打", "lore": "灰烬魔像的关节里塞着没有烧透的炭。"},
	"mimic": {"weakness": "照明", "tip": "先别伸手，看它呼不呼吸", "lore": "伪箱一动不动的时候和真箱子一样——除了它会长出一只眼。"},
	"turret": {"weakness": "走位", "tip": "五格内每两回合射一束烛火，绕开直线", "lore": "烛台哨兵自己不会动，它等的是别的影子。"},
	"guardian": {"weakness": "远程", "tip": "你不去碰井口，它就不醒", "lore": "守井者不是石头。它是井口养大的一圈影子。"},
	"sentinel": {"weakness": "重击", "tip": "它和灯芯之主同层，先清掉它", "lore": "铁哨的哨子早就丢了，只剩下站着的习惯。"},
	"shade": {"weakness": "照亮", "tip": "它半血后会逃，逃两回合又回来", "lore": "灯影没有形状，被灯照到才会显出轮廓。"},
	"wick_lord": {"weakness": "沉住气", "tip": "每三回合喷一圈烛火，站远两步", "lore": "灯芯之主坐在王座上，一直没起身。"},
	"moth": {"weakness": "任何一击", "tip": "它快但是很脆", "lore": "灯蛾扑火。这不是比喻。"},
	"brute": {"weakness": "走位", "tip": "它走得直，可以绕", "lore": "锈墩是锈径里长胖的守卫。"},
	"spitter": {"weakness": "贴脸", "tip": "它三格之内会吐镜片", "lore": "吐镜者的喉咙里全是碎镜片。"},
	"ember_hound": {"weakness": "火免——不行，就绕", "tip": "一回合扑两下，别被它贴上", "lore": "余烬犬靠闻火味找路。"},
	"shade_hound": {"weakness": "照明", "tip": "半血后会退回井边的影子里", "lore": "井影犬只在暗处现身。"},
	"sporus": {"weakness": "远程打", "tip": "它靠近就炸，保持距离", "lore": "孢囊鼓起来的时候要小心。"},
	"bone_hound": {"weakness": "任何技能", "tip": "它跑得快，追你的路线很直", "lore": "骨犬只剩下骨头，还是那么听话。"},
	"mirror_knight": {"weakness": "重击", "tip": "甲厚，别用平A硬碰", "lore": "镜骑的甲能照出你的脸。"},
	"ash_wraith": {"weakness": "照明", "tip": "飘忽，等它进灯下再打", "lore": "灰魂是被灰埋住的人留下的一口气。"},
	"ember_sprite": {"weakness": "任何一击", "tip": "它很小但很快，别让它近身", "lore": "火星是灯芯落下来的渣。"},
	"chain_guard": {"weakness": "远程", "tip": "它只有你靠近才动手", "lore": "链卫的链子拴在墙上，另一头拴着它自己。"},
	"well_serpent": {"weakness": "贴脸", "tip": "三格内会吐信，别停在一条直线上", "lore": "井蛇从井壁的缝里钻出来。"},
	"deep_crawler": {"weakness": "灯爆", "tip": "它从更深的层爬上来，甲很厚", "lore": "深爬的壳上刻着旧字。"},
	"shadow_priest": {"weakness": "贴脸", "tip": "四格内放冷箭，靠近就熄灭", "lore": "影祭在念一段听不清的经。"},
	"lantern_thief": {"weakness": "任何技能", "tip": "半血就跑，追它不如伏击", "lore": "偷灯贼只偷灯油，不偷灯。"},
	"gate_keeper": {"weakness": "重击", "tip": "它站得很直，你不动它就不动", "lore": "守门人是王座前最后一班岗。"},
	"ash_scribe": {"weakness": "照明", "tip": "被击退，退完又回来", "lore": "灰书记怀里那卷纸，烧了一半还在写。"},
}

static func get_entry(enemy_id: String) -> Dictionary:
	return ENTRIES.get(enemy_id, {})

static func count() -> int:
	return ENTRIES.size()

static func ids() -> Array:
	return ENTRIES.keys()

static func entry_for(enemy_id: String) -> Dictionary:
	var row: Dictionary = ENTRIES.get(enemy_id, {})
	return row
