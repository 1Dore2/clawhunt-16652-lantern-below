class_name LevelRef
extends Node2D

## Data holder scene for each floor (scenes/level_01.tscn ... level_06.tscn).
## Referenced by scene_id in trajectories, reviews and bug reports.

@export var floor_index: int = 1

func scene_id() -> String:
	return LevelData.scene_id(floor_index)

func floor_name() -> String:
	return LevelData.floor_name(floor_index)

func theme() -> String:
	return LevelData.theme(floor_index)
