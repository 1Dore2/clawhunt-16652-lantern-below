# review — 试玩评审与缺陷复现

| 文件 | 内容 |
|---|---|
| `reviews.jsonl` | 6 条内部试玩评审（字段：review_id / reviewer_id / commit / trajectory_id / scene_id / frame / t_ms / rating / verdict / text） |
| `bugs.jsonl` | 5 条缺陷：3 条已修复（带 fix_commit），2 条已知未修（如实标 fixed=false） |

说明：
- 评审是**内部试玩（开发方）**，不是外部玩家；reviewer_id 用 internal-playtest-0x。
- 每条都带 `commit`（录制所用源码提交 0609228；轨迹数据提交为 206f6aa）与 `scene_id`（对应 `project/scenes/level_0N.tscn`）；
  另有 `trajectory_id` + `frame` / `t_ms`，锚定到 `trajectory/<trajectory_id>/state.jsonl` 的同一帧快照（frame、t_ms、scene_id 与快照一致）。
- 校验：`python verify/check_review_refs.py review/ project/`（同时校验 commit / scene 存在，以及 trajectory 的 frame / t_ms / scene_id 与快照一致）
