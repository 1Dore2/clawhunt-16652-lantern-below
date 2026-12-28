# review — 试玩评审与缺陷复现

| 文件 | 内容 |
|---|---|
| `reviews.jsonl` | 6 条内部试玩评审（字段：review_id / reviewer_id / commit / scene_id / frame / t_ms / rating / verdict / text） |
| `bugs.jsonl` | 5 条缺陷：3 条已修复（带 fix_commit），2 条已知未修（如实标 fixed=false） |

说明：
- 评审是**内部试玩（开发方）**，不是外部玩家；reviewer_id 用 internal-playtest-0x。
- 每条都带 `commit`（对应 `project/` 的 git 提交）与 `scene_id`（对应 `project/scenes/level_0N.tscn`）；
  `frame` / `t_ms` 对应 `trajectory/traj-0001`、`traj-0002` 的同一时刻。
- 校验：`python verify/check_review_refs.py review/ project/`
