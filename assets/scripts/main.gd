extends Node

#saves
var save_path = "user://flappybird_score.save"

@export var pipe_scene: PackedScene

var game_running: bool;
var game_over: bool;
var scroll;
var score;
var high_score: int = 0;
const SCROLL_SPEED: int = 4;
var screen_size: Vector2i;
var ground_height : int;
var pipes: Array;
const PIPE_DELAY: int = 100;
const PIPE_RANGE: int = 200; #controls pipe generation
var music;

@onready var bird: CharacterBody2D = $bird
@onready var ground: Area2D = $ground
@onready var pipetimer: Timer = $pipetimer
@onready var scores: CanvasLayer = $scores
@onready var gayme_over: CanvasLayer = $game_over
@onready var bgmusic: AudioStreamPlayer = $bgmusic

func _ready():
	screen_size = get_window().size
	ground_height = ground.get_node("Sprite2D").texture.get_height()
	new_game();

func new_game():
	load_data() # loads data
	gayme_over.hide()
	#reset variables
	game_running = false;
	game_over = false
	score = 0;
	scores.get_node("MarginContainer/SCORE").text = str(score);
	scores.get_node("MarginContainer/HIGHEST_SCORE").text = str(high_score);
	scroll = 0;
	get_tree().call_group("pipes", "queue_free")
	pipes.clear();
	#generate new pipes
	generate_pipes()
	bird.reset();

func _input(_event):
	if game_over == false:
		if Input.is_action_just_pressed("fly"):
			if game_running == false: #if the game isn't running we start the game
				start_game();
			else:
				if bird.flying: #if the bird is flying
					bird.flap()
					check_top()

func start_game():
	music = "res://assets/music/kevin_macleod_cipher.mp3";
	bgmusic.stream = load(music)
	bgmusic.play()
	game_running = true;
	bird.flying = true;
	bird.flap()
	#start pipe timer
	pipetimer.start()

func _process(_delta):
	if game_running: 
		scroll += SCROLL_SPEED;
		#reset scroll
		if scroll >= screen_size.x: #this is to give the impression that the ground is moving
			scroll = 0;
		#move ground node
		ground.position.x = -scroll;
		#move pipes
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED #so they move
	check_high_score()


func _on_pipetimer_timeout():
	generate_pipes()

func generate_pipes():
	var pipe = pipe_scene.instantiate() #generates pipes
	pipe.position.x = screen_size.x + PIPE_DELAY
	@warning_ignore("integer_division")
	pipe.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE) #so each pipe is at a different height
	pipe.hit.connect(bird_hit)
	pipe.scored.connect(scored)
	add_child(pipe)
	pipes.append(pipe)

func scored(): #updates the player's score
	score += 1;
	scores.get_node("MarginContainer/SCORE").text = str(score) 

func check_high_score():
	if score > high_score:
		high_score = score;
	scores.get_node("MarginContainer/HIGHEST_SCORE").text = str(high_score);

func check_top():
	if bird.position.y < 0: #if the bird is off screen it is dead
		bird.falling = true;
		stop_game()

func stop_game():
	save()
	music = "res://assets/music/oof.mp3";
	bgmusic.stream = load(music);
	bgmusic.play()
	gayme_over.show()
	pipetimer.stop()
	bird.flying = false;
	game_running = false;
	game_over = true;

func bird_hit(): #so if the bird hits the pipes it is dead
	bird.falling = true;
	stop_game()

func _on_ground_hit(): #so if the bird hits the ground it stops
	bird.falling = false;
	stop_game()


func _on_game_over_restart():
	new_game()

#SAVES
func save():
	var file = FileAccess.open(save_path, FileAccess.WRITE);
	file.store_var(high_score)

func load_data():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ);
		high_score = file.get_var(high_score)
	else:
		print("no data found!")
