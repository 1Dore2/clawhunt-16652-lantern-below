# STRUCTURE — 交付结构与数据格式

## 1. 目录

| 路径 | 内容 |
|---|---|
| `project/` | Godot 4.3 工程（`project.godot`、`src/`、`scenes/`、`tests/`、`tools/`） |
| `project/scenes/` | `main.tscn` + `level_01.tscn` … `level_06.tscn`（scene_id = 文件名去掉 .tscn） |
| `design/gdd.md` | 设计草案：玩法循环 / 关卡表 / 数值表 / 状态机 / 取舍 |
| `trajectory/` | `INDEX.jsonl`、`align.csv`（合并），`traj-0001/`、`traj-0002/` |
| `trajectory/traj-000N/` | `video.mp4`（30fps）、`keyframes/`（3 张）、`input.jsonl`、`state.jsonl`、`align.csv`、`result.json` |
| `review/` | `reviews.jsonl`、`bugs.jsonl`、`README.md` |
| `verify/` | `check_align.py`、`check_review_refs.py`、`check_sources.py` |

## 2. trajectory 各文件字段

### 2.1 `align.csv`（合并，386 行数据 + 表头）

`trajectory, t_ms, frame, input_event, state_snapshot, scene_id, commit`

| 列 | 类型 | 说明 |
|---|---|---|
| `trajectory` | string | `traj-0001` / `traj-0002` |
| `t_ms` | int | 该帧的时间戳（毫秒），frame×1000/30 取整，单调不减 |
| `frame` | int | 帧号，0 起连续；与 video.mp4 的第 frame 帧一致（30 fps） |
| `input_event` | string | 该帧的操作，如 `move(0/-1)`、`skill:burst`、`item:potion_small`、`wait`、`start` |
| `state_snapshot` | string | `traj-000N/state.jsonl#行号`（1 起）——同帧的状态快照 |
| `scene_id` | string | 该帧所在场景：`level_01` … `level_06` |
| `commit` | string | 该轨迹录制时的源码 commit |

单条 `trajectory/traj-000N/align.csv` 与合并表同列，只是缺 `trajectory` 列、`state_snapshot` 为 `state.jsonl#行号`。

### 2.2 `input.jsonl`

`{"frame": int, "t_ms": int, "action": {"type": "start|move|wait|skill|use_item|interact", ...}}`（frame 0 为 `{"type":"start"}`）

### 2.3 `state.jsonl`

`{"frame", "t_ms", "scene_id", "snapshot": {turn, floor, scene_id, state, player{pos,hp,max_hp,energy,max_energy,shield,level,gold,xp,attack,defence}, enemies[{uid,type,pos,hp,stun}], enemies_alive, items}}`

### 2.4 `result.json`

`{"seed", "steps", "final_state"（dead|victory）, "final_floor", "turn", "hp", "gold", "level", "kills", "commit", "fps"}`

### 2.5 `INDEX.jsonl`

每行一条轨迹的摘要：`trajectory_id, seed, commit, fps, frames, steps, final_state, final_floor, kills, turn, duration_ms, scene_first, scene_last`。

## 3. review 字段

### `reviews.jsonl`

`review_id, reviewer_id, commit, trajectory_id, scene_id, frame, t_ms, rating(1-5), verdict(pass|fail), text`

`commit` 是录制所用源码提交；`trajectory_id` + `frame` / `t_ms` 锚定到 `trajectory/<trajectory_id>/state.jsonl` 的同一帧快照（frame、t_ms、snapshot.scene_id 必须一致，`verify/check_review_refs.py` 校验）。

### `bugs.jsonl`

`bug_id, title, scene_id, commit, fix_commit, fixed(bool), severity, steps, expected, actual, minimal_input`

## 4. 命名与版本规则

- `scene_id` 固定为 `level_01` … `level_06`。
- `commit` 均为 `project/`（= 仓库根）的 git 短哈希；`bugs.jsonl` 用 `commit`=发现时的提交、`fix_commit`=修复提交。
- `frame` 与 `t_ms` 由同一时钟派生：`t_ms = round(frame * 1000 / 30)`。
