class_name PlatformPatterns
extends RefCounted


# lane: -1 = left, 0 = center, 1 = right; gap is relative to the previous height.
# A level may contain two platforms to form a temporary fork.
const PATTERNS := [
	{
		"name": "stairs",
		"difficulty": 0,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [0.8]},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-0.8]},
		],
	},
	{
		"name": "zigzag",
		"difficulty": 0,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0]},
			{"gap": 185.0, "lanes": [1.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "precision",
		"difficulty": 1,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 190.0, "lanes": [-0.8], "small": true},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 190.0, "lanes": [0.8], "small": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "fork",
		"difficulty": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0, 1.0], "breakable_lanes": [1], "drop_lanes": [1]},
			{"gap": 185.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "tunnel",
		"difficulty": 1,
		"levels": [
			{"gap": 185.0, "lanes": [0.0]},
			{"gap": 200.0, "lanes": [0.4], "small": true},
			{"gap": 185.0, "lanes": [-0.4]},
			{"gap": 185.0, "lanes": [0.0]},
		],
	},
	{
		"name": "challenge",
		"difficulty": 3,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 205.0, "lanes": [1.0], "small": true},
			{"gap": 205.0, "lanes": [-1.0], "breakable": true, "drop": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "crumbling_stairs",
		"difficulty": 1,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.8], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [-0.8], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "fragile_fork",
		"difficulty": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [-1.0, 1.0], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "unstable_zigzag",
		"difficulty": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0], "breakable": true},
			{"gap": 185.0, "lanes": [1.0]},
			{"gap": 185.0, "lanes": [-1.0], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "spring_launch",
		"difficulty": 1,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.0], "spring": true},
			{"gap": 260.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.8]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "moving_crossing",
		"difficulty": 1,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [0.0], "moving": true},
			{"gap": 180.0, "lanes": [0.8]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
]
