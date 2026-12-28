# CHANGELOG — 16652 Lantern Below

## v1.1.4-docs（2026-12-28）

- README 的 tag 范围/数量更新为 v0.1–v1.0 + v1.1.0–v1.1.4（12 个）；review/README 字段清单补 trajectory_id

## v1.1.4 — 2026-12-28（评审锚点复核）

- `review/reviews.jsonl` 增加 `trajectory_id`，6 条评审的 frame / t_ms 重锚到 0609228 录制代码重录的轨迹（traj-0001 / traj-0002）；修正 r-004（镜偶 reach 4 格）、r-005（进入第四层 hp 37）两处描述
- `verify/check_review_refs.py` 新增校验：trajectory_id 存在、frame 在范围内、t_ms 与同帧快照一致、snapshot.scene_id 与 scene_id 一致

## v1.1.3 — 2026-12-28（交付数据复核）

- 用 0609228 的录制代码重录轨迹（数据提交 206f6aa；seed 101 / 202，220 / 166 帧）：`tools/replay_verify.gd` 两条轨迹均 0 mismatch；合并 align 386 行
- `AutoplayRunner` 写入 `input.jsonl` frame 0 `start` 行，与 STRUCTURE/check_align 的 1:1 约定一致
- 文档数字口径对齐：gdd 敌人数（32 定义 / 6 层用到 15）、README tag 与行数、SOURCES Godot 4.3.stable；check_review_refs 删除未实现校验的描述

## v1.1.0 — 2026-12-28（v1.0.0 之后的扩展：5,539 行 GDScript (wc -l, @584d833)）

- 深井：程序生成的无尽层（floor 7+，`MapGenerator`）+ 击败 boss 后按 C 继续下潜
- 敌人技能：10 种带冷却的特殊技能（`EnemySkillData` + `EnemySkillSystem`）+ AI 接入
- 内容扩容：敌人 20→32、物品 16→28、残卷 24→48、事件 8→20、灯愿 6→12、任务 9→18、成就 11→22、每个 NPC +4 句台词
- 图鉴：`BestiaryData` 32 条 + 游戏内图鉴界面（B 键）
- 战绩：`RunHistory`（user://lantern_below_history.jsonl）+ 战绩面板（T 键）
- 小地图（WorldView 右上角）+ `tools/replay_verify.gd` 回放校验（4d1e916 上 207/239 帧 0 mismatch）

## v1.0.0 — 2026-12-28（交付）

- 可运行游戏工程 `project/`（Godot 4.3）：6 层地图、20 敌人、16 物品、4 技能、18+6 条残卷、任务、成就、事件、灯愿、存档、程序合成音效、HUD/标题/结算/背包/残卷/帮助界面
- 单元测试 223 断言（`project/tests/run_tests.gd`）
- 自动试玩 bot + 录制器：windowed `--fixed-fps 30` 出帧 → `trajectory/traj-0001`、`traj-0002`（video + input/state/align）
- 试玩评审 6 条 + 缺陷 5 条（`review/`）
- 校验脚本 `verify/check_align.py`、`check_review_refs.py`、`check_sources.py`
- 文档：README / STRUCTURE / SOURCES / AVAILABILITY / design/gdd.md
- 版本：tag v0.1 → v0.6（开发里程碑）→ v1.0（交付）

## v0.6.0 — 事件与灯愿

- `EventData` 8 条楼层事件 + `EventSystem`（每 18 floor_turn）
- `BlessingData` 6 条灯愿 + `BlessingSystem`（清层下楼时授予）
- `AudioSynth` 程序合成 13 种音效；`SaveManager` JSON 存档

## v0.5.0 — 状态/生成/任务/残卷/成就

- `StatusSystem`（毒 2 / 灼烧 3）、`SpawnerSystem`（每 15 floor_turn）
- `QuestData`/`QuestSystem`、`AchievementData`/`AchievementSystem`、`CodexSystem`
- 212 断言测试

## v0.4.0 — 自动试玩与修复

- `AutoplayBot` + `AutoplayRunner`（截图 + input/state/align）
- 修复：RNG 撞全局 randf（确定性）、第 2 层不连通

## v0.3.0 — 界面

- HUD、标题/设置、GameScreen（暂停/背包/残卷/帮助/结算）、WorldView、6 个 level 场景

## v0.2.0 — 规则层

- `GameState`、`CombatSystem`、`AiSystem`（8 种 AI 模式）

## v0.1.0 — 数据与核心

- 常量、RNG、网格、6 层地图、敌人/物品/技能/对话/残卷数据表
