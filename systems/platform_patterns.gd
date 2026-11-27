class_name PlatformPatterns
extends RefCounted


# lane: -1 = left, 0 = center, 1 = right; gap is relative to the previous height.
# A level may contain two platforms to form a temporary fork.
const PATTERNS := [
	{
		"name": "stairs",
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [0.8]},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-0.8]},
		],
	},
	{
		"name": "zigzag",
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0]},
			{"gap": 185.0, "lanes": [1.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "precision",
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
		"weight": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0, 1.0], "breakable_lanes": [1], "drop_lanes": [1]},
			{"gap": 185.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "tunnel",
		"levels": [
			{"gap": 185.0, "lanes": [0.0]},
			{"gap": 200.0, "lanes": [0.4], "small": true},
			{"gap": 185.0, "lanes": [-0.4]},
			{"gap": 185.0, "lanes": [0.0]},
		],
	},
	{
		"name": "challenge",
		"weight": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 205.0, "lanes": [1.0], "small": true},
			{"gap": 205.0, "lanes": [-1.0], "breakable": true, "drop": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "crumbling_stairs",
		"weight": 2,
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
		"weight": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [-1.0, 1.0], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
	{
		"name": "unstable_zigzag",
		"weight": 2,
		"levels": [
			{"gap": 180.0, "lanes": [0.0]},
			{"gap": 185.0, "lanes": [-1.0], "breakable": true},
			{"gap": 185.0, "lanes": [1.0]},
			{"gap": 185.0, "lanes": [-1.0], "breakable": true},
			{"gap": 180.0, "lanes": [0.0]},
		],
	},
]
