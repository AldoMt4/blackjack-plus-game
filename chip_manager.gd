# chip_manager.gd
# Handles chip spawning, stacking, and management
class_name ChipManager

var chip_scene: PackedScene
var chip_container: Node2D
var chip_stack_height := 3.0  # Vertical offset between stacked chips
var chip_positions := {
	25: Vector2(240, 400),  # Left stack for $25 chips
	10: Vector2(280, 400), # Middle stack for $10 chips
	5: Vector2(320, 400)    # Right stack for $5 chips
}
var chip_stacks := {}  # Dictionary to track chip counts per type

func _init(container: Node2D, scene: PackedScene):
	chip_container = container
	chip_scene = scene

func spawn_chip(bet_amount: int):
	if not chip_container or not chip_scene:
		return
	
	# Determine chip type (frame) based on bet amount
	var chip_type: int
	match bet_amount:
		25:
			chip_type = 0
		10:
			chip_type = 1
		5:
			chip_type = 2
		_:
			# Default to frame 0 for other amounts
			chip_type = 0
	
	# Initialize stack count for this chip type if needed
	if not chip_stacks.has(chip_type):
		chip_stacks[chip_type] = 0
	
	# Create chip
	var chip = chip_scene.instantiate()
	chip_container.add_child(chip)
	
	# Set chip frame
	var animated_sprite = chip.get_node("AnimatedSprite2D")
	if animated_sprite:
		animated_sprite.frame = chip_type
	
	# Calculate position - stack on top of same color chips
	var stack_count = chip_stacks[chip_type]
	var base_pos = chip_positions.get(bet_amount, chip_positions[25])  # Default to $25 position
	var y_offset = stack_count * chip_stack_height
	chip.position = base_pos + Vector2(0, -y_offset)
	
	# Increment stack count for this chip type
	chip_stacks[chip_type] += 1

func clear_chips():
	if chip_container:
		for child in chip_container.get_children():
			child.queue_free()
	chip_stacks.clear()  # Reset stack counts

func set_positions(positions: Dictionary):
	chip_positions = positions

func set_stack_height(height: float):
	chip_stack_height = height

# Spawn multiple chips to represent a total amount
# Breaks down the amount into maximum denominations ($25, $10, $5)
func spawn_chips_for_amount(total_amount: int):
	if not chip_container or not chip_scene:
		return
	
	var remaining = total_amount
	var denominations = [25, 10, 5]  # Ordered from highest to lowest
	
	# Break down amount into chips (greedy algorithm)
	for denom in denominations:
		var count = remaining / denom
		for i in range(count):
			spawn_chip(denom)
			remaining -= denom
