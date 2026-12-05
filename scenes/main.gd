extends Node

var game_running : bool 
var game_over : bool 
var scroll
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200
var score 
@export var pipe_scene : PackedScene

func check_top():
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game():
	$LoseSound.play()
	$PipeTimer.stop()
	$Bird.fly = false
	game_running = false
	game_over = true
	$GameOverLayer.show()
 
func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()
	
func new_game():
	game_running=false
	game_over = false
	score = 0 
	scroll = 0
	$Bird.reset()
	for pipe in pipes:
		pipe.queue_free()
	pipes.clear()
	generate_pipe()
	$Score.text = "Score : " + str(score)
	$GameOverLayer.hide()
	

func _input(event):
	if game_over == false :
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Bird.fly:
						$Bird.flap()
						$JumpSound.play()

func start_game():
	game_running = true
	$Bird.fly = true
	$Bird.flap()
	$PipeTimer.start()
	

func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		if scroll >= screen_size.x:
			scroll = 0
		$Ground.position.x = -scroll
		
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED
			check_top()

func generate_pipe():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = screen_size.x + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height)/2 + randi_range(-PIPE_RANGE,PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	add_child(pipe)
	pipes.append(pipe)
	pipe.scored.connect(scored)

func scored():
	score += 1
	$Score.text = "Score : " + str(score)


func _on_pipe_timer_timeout() -> void:
	generate_pipe()
	
func bird_hit():
	$Bird.falling = true
	stop_game()


func _on_ground_hit() -> void:
	$Bird.falling = false
	stop_game()


func _on_game_over_layer_restart() -> void:
	new_game()
