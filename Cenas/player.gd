extends CharacterBody2D

# --- Configurações ---
@export var speed = 300.0
@export var jump_velocity = -400.0
@export var vida_max = 10
@export var dano_ataque = 2

# --- Nós ---
@onready var animation: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_area: Area2D = $AttackArea
@onready var collision_ataque: CollisionShape2D = $AttackArea/Collision
@onready var barra_de_vida: ProgressBar = $ProgressBar
@onready var invul_timer: Timer = $InvulTimer
@onready var collision_principal: CollisionShape2D = $CollisionShape2D
@onready var hud: Label = $"../Hud/Moeda"

# --- Estado ---
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var vida = vida_max
var atacando = false
var levando_hit = false
var is_dead = false
var contador_de_moeda: int = 0

# Variável para guardar a distância do ataque
var attack_offset: float

func _ready():
	add_to_group("player")
	barra_de_vida.max_value = vida_max
	barra_de_vida.value = vida
	hud.text = "Moedas: 0"
	
	# --- AUTO-AJUSTE DE HITBOX ---
	# Pega a posição que você colocou no editor e centraliza para o script controlar
	attack_offset = abs(collision_ataque.position.x)
	if attack_offset == 0: # Caso você tenha movido o pai em vez do filho
		attack_offset = abs(attack_area.position.x)
	
	collision_ataque.position.x = attack_offset
	attack_area.position.x = 0
	# ------------------------------

	collision_ataque.disabled = true
	
	if not invul_timer.timeout.is_connected(_on_invul_timer_timeout):
		invul_timer.timeout.connect(_on_invul_timer_timeout)

func _physics_process(delta: float):
	if is_dead: return

	if not is_on_floor():
		velocity.y += gravity * delta

	if atacando:
		velocity.x = move_toward(velocity.x, 0, speed)
	else:
		var direction = Input.get_axis("esquerda", "direita")
		var current_speed = speed * 0.5 if levando_hit else speed
		velocity.x = direction * current_speed

		if direction != 0:
			sprite.flip_h = direction < 0
			# Move a colisão para o lado que o player está olhando
			collision_ataque.position.x = attack_offset * direction

		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity

		if Input.is_action_just_pressed("ataque"):
			atacar()

	atualizar_animacoes()
	move_and_slide()

func atacar():
	if atacando: return
	
	atacando = true
	animation.play("attack")
	
	# Espera o frame da física para garantir que a posição X atualizou
	await get_tree().physics_frame
	
	# Liga a colisão
	collision_ataque.disabled = false
	
	# Dá um tempo para o Godot processar quem foi atingido
	await get_tree().physics_frame
	await get_tree().physics_frame
	
	var corpos = attack_area.get_overlapping_bodies()
	for corpo in corpos:
		if corpo == self: continue
		if corpo.is_in_group("inimigo") or corpo.is_in_group("bau"):
			if corpo.has_method("take_damage"):
				corpo.take_damage(dano_ataque)
				print("ACERTOU: ", corpo.name)
	
	# Mantém a hitbox ativa por um curto período da animação
	await get_tree().create_timer(0.15).timeout
	
	collision_ataque.disabled = true
	atacando = false

func atualizar_animacoes():
	if is_dead: return
	
	if levando_hit:
		if animation.current_animation != "hit":
			animation.play("hit")
		return

	if atacando:
		if animation.current_animation != "attack":
			animation.play("attack")
	elif not is_on_floor():
		animation.play("jump" if velocity.y < 0 else "fall")
	elif velocity.x != 0:
		animation.play("run")
	else:
		animation.play("idle")

func take_damage(amount: int):
	if is_dead or invul_timer.time_left > 0: return
	vida -= amount
	barra_de_vida.value = vida
	if vida <= 0: die()
	else:
		levando_hit = true
		invul_timer.start(0.5)
		var knockback_dir = 1 if sprite.flip_h else -1
		velocity.x = knockback_dir * 250
		velocity.y = -150

func _on_invul_timer_timeout():
	levando_hit = false

func die():
	is_dead = true
	velocity = Vector2.ZERO
	collision_principal.set_deferred("disabled", true)
	animation.play("death")
	await get_tree().create_timer(2.0).timeout
	get_tree().reload_current_scene()

func coletaMoeda():
	contador_de_moeda += 1
	hud.text = "Moedas: " + str(contador_de_moeda)
