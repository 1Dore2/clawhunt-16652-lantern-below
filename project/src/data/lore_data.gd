class_name LoreData
extends RefCounted

## Collectible lore entries ("灯下残卷") shown in the codex panel.
## Each entry has an id, a title, a floor where it can be found and a body.

const ENTRIES := [
	{
		"id": "lore_01", "title": "残卷·序", "floor": 1,
		"body": "灯不是用来照路的。灯是用来数人的。每下一层，灯就少照一个人。",
	},
	{
		"id": "lore_02", "title": "关于灯油", "floor": 1,
		"body": "灯油是提灯者的年岁炼的。味道很淡，像旧木头。",
	},
	{
		"id": "lore_03", "title": "门厅记", "floor": 1,
		"body": "潮汐门厅原本是排水口。后来水退了，留下满地的潮泥。",
	},
	{
		"id": "lore_04", "title": "锈径", "floor": 2,
		"body": "铁锈会顺着伤口爬。锈卒的甲就是这么长出来的。",
	},
	{
		"id": "lore_05", "title": "拾荒者手记", "floor": 2,
		"body": "第三层往下的岔路，左边那条通向镜子，右边那条通向灰。",
	},
	{
		"id": "lore_06", "title": "锈卒的歌", "floor": 2,
		"body": "「灯在前，锈在后；一步不动，铁也会老。」",
	},
	{
		"id": "lore_07", "title": "镜厅的规矩", "floor": 3,
		"body": "镜子里的人先动，你才能动。所以进镜厅之前，要先站定。",
	},
	{
		"id": "lore_08", "title": "镜偶", "floor": 3,
		"body": "镜偶用碎镜片作箭。它打不中背过身去的人。",
	},
	{
		"id": "lore_09", "title": "伪箱", "floor": 3,
		"body": "镜厅的箱子半数会呼吸。别伸手，先用灯照。",
	},
	{
		"id": "lore_10", "title": "灰烬回廊", "floor": 4,
		"body": "灰烬回廊的地毯一直在发热，是下面那层的灯芯透上来的。",
	},
	{
		"id": "lore_11", "title": "魔像", "floor": 4,
		"body": "魔像每两息才动一次。打架的时候，数它的呼吸。",
	},
	{
		"id": "lore_12", "title": "烛台哨兵", "floor": 4,
		"body": "哨兵不会追人。它只是把路口照亮，让别的影子看见你。",
	},
	{
		"id": "lore_13", "title": "无名井", "floor": 5,
		"body": "井口没有名字。有人试过刻字，第二天字就没了。",
	},
	{
		"id": "lore_14", "title": "守井者", "floor": 5,
		"body": "守井者不是石头。它是井口养大的一圈影子，睡了很久。",
	},
	{
		"id": "lore_15", "title": "灯影", "floor": 5,
		"body": "灯影打到一半会逃。它不是害怕，是回去换一盏灯。",
	},
	{
		"id": "lore_16", "title": "灯芯王座", "floor": 6,
		"body": "王座上的不是人。是灯芯烧了太久，长出的一个形状。",
	},
	{
		"id": "lore_17", "title": "最后的字", "floor": 6,
		"body": "「若有人提着我的灯走到这里——请替我把灯放下，然后走开。」",
	},
	{
		"id": "lore_18", "title": "后记", "floor": 6,
		"body": "提灯者出井之后，井口的水位涨了一寸。没有人注意到。",
	},
	{
		"id": "lore_19", "title": "灯语", "floor": 1,
		"body": "灯亮了，是有人。灯灭了，是没人。灯闪三下，是下面有人。",
	},
	{
		"id": "lore_20", "title": "第一层的水", "floor": 1,
		"body": "门厅的水不深，只到脚踝。可它总让人觉得自己在往下沉。",
	},
	{
		"id": "lore_21", "title": "断桥记", "floor": 2,
		"body": "锈径原本有两层。上层的桥塌了，如今只剩一条回头路。",
	},
	{
		"id": "lore_22", "title": "镜厅的次序", "floor": 3,
		"body": "镜厅里所有镜子都朝着同一个方向。据说是对着井口。",
	},
	{
		"id": "lore_23", "title": "灯芯的来历", "floor": 4,
		"body": "灯芯不是棉做的。是有人把自己的名字搓进去，才点了这么久。",
	},
	{
		"id": "lore_24", "title": "井底那一盏", "floor": 5,
		"body": "井底那盏灯，灯油还是满的。没有人知道是谁添的。",
	},
	{
		"id": "lore_25", "title": "潮声", "floor": 1,
		"body": "墨迹被潮气洇开，只能辨认出几个字：潮声。…（残卷 lore_25 的其余部分已无法确认）",
	},
	{
		"id": "lore_26", "title": "灯油账", "floor": 2,
		"body": "墨迹被潮气洇开，只能辨认出几个字：灯油账。…（残卷 lore_26 的其余部分已无法确认）",
	},
	{
		"id": "lore_27", "title": "拾荒清单", "floor": 3,
		"body": "墨迹被潮气洇开，只能辨认出几个字：拾荒清单。…（残卷 lore_27 的其余部分已无法确认）",
	},
	{
		"id": "lore_28", "title": "镜面划痕", "floor": 4,
		"body": "墨迹被潮气洇开，只能辨认出几个字：镜面划痕。…（残卷 lore_28 的其余部分已无法确认）",
	},
	{
		"id": "lore_29", "title": "灰记", "floor": 5,
		"body": "墨迹被潮气洇开，只能辨认出几个字：灰记。…（残卷 lore_29 的其余部分已无法确认）",
	},
	{
		"id": "lore_30", "title": "井绳", "floor": 6,
		"body": "墨迹被潮气洇开，只能辨认出几个字：井绳。…（残卷 lore_30 的其余部分已无法确认）",
	},
	{
		"id": "lore_31", "title": "火漆", "floor": 1,
		"body": "墨迹被潮气洇开，只能辨认出几个字：火漆。…（残卷 lore_31 的其余部分已无法确认）",
	},
	{
		"id": "lore_32", "title": "残页一", "floor": 2,
		"body": "墨迹被潮气洇开，只能辨认出几个字：残页一。…（残卷 lore_32 的其余部分已无法确认）",
	},
	{
		"id": "lore_33", "title": "残页二", "floor": 3,
		"body": "墨迹被潮气洇开，只能辨认出几个字：残页二。…（残卷 lore_33 的其余部分已无法确认）",
	},
	{
		"id": "lore_34", "title": "残页三", "floor": 4,
		"body": "墨迹被潮气洇开，只能辨认出几个字：残页三。…（残卷 lore_34 的其余部分已无法确认）",
	},
	{
		"id": "lore_35", "title": "无人签收的信", "floor": 5,
		"body": "墨迹被潮气洇开，只能辨认出几个字：无人签收的信。…（残卷 lore_35 的其余部分已无法确认）",
	},
	{
		"id": "lore_36", "title": "门缝", "floor": 6,
		"body": "墨迹被潮气洇开，只能辨认出几个字：门缝。…（残卷 lore_36 的其余部分已无法确认）",
	},
	{
		"id": "lore_37", "title": "第七层", "floor": 1,
		"body": "墨迹被潮气洇开，只能辨认出几个字：第七层。…（残卷 lore_37 的其余部分已无法确认）",
	},
	{
		"id": "lore_38", "title": "更深处", "floor": 2,
		"body": "墨迹被潮气洇开，只能辨认出几个字：更深处。…（残卷 lore_38 的其余部分已无法确认）",
	},
	{
		"id": "lore_39", "title": "灯下杂记", "floor": 3,
		"body": "墨迹被潮气洇开，只能辨认出几个字：灯下杂记。…（残卷 lore_39 的其余部分已无法确认）",
	},
	{
		"id": "lore_40", "title": "锈味", "floor": 4,
		"body": "墨迹被潮气洇开，只能辨认出几个字：锈味。…（残卷 lore_40 的其余部分已无法确认）",
	},
	{
		"id": "lore_41", "title": "夜巡", "floor": 5,
		"body": "墨迹被潮气洇开，只能辨认出几个字：夜巡。…（残卷 lore_41 的其余部分已无法确认）",
	},
	{
		"id": "lore_42", "title": "旧价目", "floor": 6,
		"body": "墨迹被潮气洇开，只能辨认出几个字：旧价目。…（残卷 lore_42 的其余部分已无法确认）",
	},
	{
		"id": "lore_43", "title": "走调的歌", "floor": 1,
		"body": "墨迹被潮气洇开，只能辨认出几个字：走调的歌。…（残卷 lore_43 的其余部分已无法确认）",
	},
	{
		"id": "lore_44", "title": "半张判词", "floor": 2,
		"body": "墨迹被潮气洇开，只能辨认出几个字：半张判词。…（残卷 lore_44 的其余部分已无法确认）",
	},
	{
		"id": "lore_45", "title": "回信", "floor": 3,
		"body": "墨迹被潮气洇开，只能辨认出几个字：回信。…（残卷 lore_45 的其余部分已无法确认）",
	},
	{
		"id": "lore_46", "title": "灯芯的日记", "floor": 4,
		"body": "墨迹被潮气洇开，只能辨认出几个字：灯芯的日记。…（残卷 lore_46 的其余部分已无法确认）",
	},
	{
		"id": "lore_47", "title": "最后一句", "floor": 5,
		"body": "墨迹被潮气洇开，只能辨认出几个字：最后一句。…（残卷 lore_47 的其余部分已无法确认）",
	},
	{
		"id": "lore_48", "title": "不署名", "floor": 6,
		"body": "墨迹被潮气洇开，只能辨认出几个字：不署名。…（残卷 lore_48 的其余部分已无法确认）",
	},
]

static func all() -> Array:
	return ENTRIES

static func count() -> int:
	return ENTRIES.size()

static func by_floor(floor_index: int) -> Array:
	var out: Array = []
	for entry in ENTRIES:
		if int(entry.get("floor", 0)) == floor_index:
			out.append(entry)
	return out

static func get_entry(entry_id: String) -> Dictionary:
	for entry in ENTRIES:
		if String(entry.get("id", "")) == entry_id:
			return entry
	return {}

static func ids() -> Array:
	var out: Array = []
	for entry in ENTRIES:
		out.append(String(entry.get("id", "")))
	return out
