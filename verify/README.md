# verify — 校验脚本

| 脚本 | 命令 | 通过输出 |
|---|---|---|
| `check_align.py` | `python verify/check_align.py trajectory/align.csv` | `OK: N rows, timestamps monotonic, frames contiguous, all scene_ids resolved` |
| `check_review_refs.py` | `python verify/check_review_refs.py review/ project/` | `OK: N records ... all commit/scene references resolved` |
| `check_sources.py` | `python verify/check_sources.py SOURCES.md project/` | `OK: SOURCES.md valid ...` |

Python 3.9+（标准库，无第三方依赖）。三个脚本都在仓库根目录运行。
