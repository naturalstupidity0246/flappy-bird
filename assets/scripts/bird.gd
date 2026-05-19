extends CharacterBody2D

const GRAVITY: int = 1000;
const MAX_VEL: int = 600; #max fall speed
const FLAP_SPEED: int = -500;
var flying: bool = false; #active when the bird hasnt hit anything
var falling: bool = false; #active when it does
const START_POS = Vector2(100, 400);

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready():
	reset()

func reset():
	falling = false;
	flying = false;
	position = START_POS;
	set_rotation(0) #resets any rotation that has been applied

func _physics_process(delta):
	if flying or falling:
		velocity.y += GRAVITY * delta;
		#terminal velocity
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL;
		if flying: #checks if the bird is flying
			set_rotation(deg_to_rad(velocity.y * 0.05))
			anim.play()
		elif falling:
			set_rotation(PI/2) #facing down
			anim.stop()
		move_and_collide(velocity * delta) #makes it move
	else:
		anim.stop()

func flap():
	velocity.y = FLAP_SPEED #allows the bird to fly upwards
