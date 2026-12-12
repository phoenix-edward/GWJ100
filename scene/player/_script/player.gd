class_name Player
extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -600.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	#var collision: KinematicCollision2D = move_and_collide(velocity * delta, true)
	#var valid_colliders: Array[PhysicsBody2D]
	#while collision:
	#	if collision.get_collider() is Breakable:
	#		if not collision.get_normal().dot(get_floor_normal()) < .8:
	#			valid_colliders.append(collision.get_collider())
	#	else:
	#		valid_colliders.append(collision.get_collider())
	#	add_collision_exception_with(collision.get_collider())
	#	collision = move_and_collide(velocity * delta, true)
	#
	#for collider in valid_colliders:
	#	remove_collision_exception_with(collider)
		
	move_and_slide()

	for body: PhysicsBody2D in get_collision_exceptions():
		remove_collision_exception_with(body)
