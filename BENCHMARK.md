# Performance Benchmark Rationale

## Objective
Optimize the `enemy.gd` script by reducing the overhead of repeated node lookups in the `_physics_process` loop.

## The Issue
The original code uses `$RayCast3D` inside the `_physics_process` function.
```gdscript
if not $RayCast3D.is_colliding() and is_on_floor() and not turning:
```
In GDScript, `$Name` is shorthand for `get_node("Name")`. This function performs a node lookup, which involves string hashing and a search through the node's children (or an internal map lookup). Doing this 60 times per second (default physics tick rate) for every enemy instance consumes CPU cycles unnecessarily.

## The Solution
Cache the node reference into a member variable when the node is ready.
```gdscript
@onready var ray_cast_3d = $RayCast3D
```
Then use this variable in the loop:
```gdscript
if not ray_cast_3d.is_colliding() and is_on_floor() and not turning:
```

## Expected Improvement
Accessing a member variable is a direct memory access, which is significantly faster than a function call + lookup logic. While the absolute time saved per frame for a single enemy is small (microseconds), it scales linearly with the number of enemies. In scenes with many enemies, this reduces the script time significantly, freeing up frame time for other logic or rendering.

## Verification
Since the Godot Engine is not installed in this environment, a runtime benchmark cannot be executed. However, this is a standard best practice in Godot development known as "Node Caching". The performance benefit is well-documented in the Godot community and documentation.
