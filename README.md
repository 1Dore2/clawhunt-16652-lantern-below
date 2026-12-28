# ClawHunt #16652 — Lantern Below（灯下六层）· 可运行游戏工程

「B3 可运行游戏工程 · 独立中型项目 · 专家」任务交付：一套**原创 Godot 4 工程** + 时间对齐的**游玩轨迹** + 逐版本场景定位的**试玩评审**。

- 引擎：Godot 4.3（GDScript，无外部插件）
- 规模：6 层地图 + 深井无尽层（程序生成）/ 32 敌人 / 28 物品 / 4 技能 / 48 条残卷 / 10 种敌人技能 / 18 任务 / 22 成就 / 20 事件 / 12 灯愿；GDScript 5,587 行（wc -l，50 个 .gd）
- 版本历史：`project/` 所在仓库 ≥40 commit，tag `v0.1`–`v1.0` + `v1.1.0`–`v1.1.4`（共 12 个，见 `git tag`）

## 快速开始（最快 3 条命令）

> 首次 clone 已随仓库带 `project/.godot/global_script_class_cache.cfg`（Godot 类名缓存），可直接跑。
> 若换 Godot 版本后出现 `Could not find type ...` 的 Parse Error：先执行一次 `godot --headless --path project --import` 重建缓存即可。

```bat
:: 1) 运行（需要 Godot 4.3；免费开源：godotengine.org）
godot --path project/

:: 2) 无头自检（退出码 0 即通过）
godot --headless --path project/ --quit

:: 3) 单元测试（268 条断言）
godot --headless --path project --script res://tests/run_tests.gd
```

界面操作：`WASD`/方向键 移动；`空格` 等待；`E` 交谈；`1-4` 技能；`I` 背包；`C` 残卷；`H` 帮助；`Esc` 暂停。

## 目录结构

```
16652/
  README.md  STRUCTURE.md  SOURCES.md  AVAILABILITY.md  LICENSE
  project/                 可运行游戏工程（Godot 4.3）
    project.godot  export_presets.cfg  icon.svg
    src/                   源码（core/data/systems/game/ui/render/scenes/tools）
    scenes/                main.tscn + level_01..level_06.tscn
    tests/                 run_tests.gd 等（GDScript 单元测试）
    tools/                 replay_verify.gd（回放校验）
  design/gdd.md            设计草案（副本/入口）
  trajectory/              游玩轨迹（video + input/state/align）
  review/                  试玩评审 + 缺陷
  verify/                  三个校验脚本
```

## 验收条款逐条对应

| # | 订单条款 | 交付在哪里 | 怎么验 |
|---|---|---|---|
| 1 | 一套「独立中型项目·可运行游戏工程」材料 + 结构/格式说明 | 本仓库；`STRUCTURE.md`（字段定义）、`design/gdd.md` | 读 `STRUCTURE.md` |
| 2 | 工程能运行 / 轨迹三要素可对齐 / 评审可定位到版本场景 | `project/`、`trajectory/`、`review/` | `godot --headless --path project/ --quit`；`python verify/check_align.py trajectory/align.csv`；`python verify/check_review_refs.py review/ project/` |
| 3 | 写明可供量 | `AVAILABILITY.md` | 读文件 |
| 4 | 附来源与授权说明 | `SOURCES.md`、`LICENSE` | `python verify/check_sources.py SOURCES.md project/` |

## 验证命令一览（全部可复现）

```bat
godot --headless --path project/ --quit
godot --headless --path project --script res://tests/run_tests.gd      :: TESTS passed=268 failed=0
python verify/check_align.py trajectory/align.csv                      :: OK: 386 rows ...
godot --headless --path project --script res://tools/replay_verify.gd -- "%CD%/trajectory/traj-0001"  :: REPLAY OK: 220 frames, 0 mismatch
python verify/check_review_refs.py review/ project/                    :: OK: 11 records ...
python verify/check_sources.py SOURCES.md project/                     :: OK: ...
git -C project log --oneline | wc -l                                   :: >= 40 (仓库根即 .git)
git -C project tag                                                     :: v0.1 ... v1.1.4（12 个）
```

> 说明：仓库根目录就是 `16652/` 这一层，`.git` 在仓库根；`git -C project ...` 同样可用。
