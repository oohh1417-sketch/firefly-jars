extends Node
## Random play on many levels: every time Puzzle.is_stuck says "stuck", an unlimited search must
## agree that no solution can be reached. Prints any position where they disagree.
func _full_unsolvable(start: Dictionary) -> bool:
	var seen := {Puzzle._key(start): true}
	var q := [start]
	while not q.is_empty():
		var s: Dictionary = q.pop_back()
		if Puzzle.is_solved(s):
			return false
		for a in s.jars.size():
			if Puzzle.is_jar_done(s.jars[a]): continue   # the game won't pick up a finished jar
			for b in s.jars.size():
				if Puzzle.can_pour(s, a, b):
					var nx := Puzzle.copy(s)
					Puzzle.pour(nx, a, b)
					var k := Puzzle._key(nx)
					if not seen.has(k):
						seen[k] = true
						q.append(nx)
		if seen.size() > 300000:
			return false
	return true

func _ready():
	var lo := int(OS.get_environment("FROM")); var hi := int(OS.get_environment("TO")); var runs := int(OS.get_environment("RUNS"))
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	var stuck := 0; var bad := 0; var dead_with_moves := 0
	for lv in range(lo, hi + 1):
		for r in runs:
			var s := Puzzle.generate(lv)
			for step in 200:
				if Puzzle.is_solved(s): break
				if Puzzle.is_stuck(s):
					stuck += 1
					if Puzzle.any_pours(s): dead_with_moves += 1
					if not _full_unsolvable(s):
						bad += 1
						print("FALSE STUCK lv ", lv, " ", Puzzle._key(s))
					break
				var moves := []
				for a in s.jars.size():
					if Puzzle.is_jar_done(s.jars[a]): continue
					for b in s.jars.size():
						if Puzzle.can_pour(s, a, b): moves.append([a, b])
				var m: Array = moves[rng.randi() % moves.size()]
				Puzzle.pour(s, m[0], m[1])
	print("STUCKCHECK stuck=", stuck, " with_moves=", dead_with_moves, " false=", bad)
	get_tree().quit()
