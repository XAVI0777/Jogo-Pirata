extends CharacterBody2D

const SPEED = 120.0 
const DANO_INIMIGO = 3

@onready var animation: AnimationPlayer = $Animation
@onready var ray: RayCast2D = $Ray
@onready var attack_area: Area2D = $AttackArea 
@onready var barra_de_vida: ProgressBar = $ProgressBar

@export var direction := -1
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var atacando = false
var is_dead = false
var levando_hit = false
var vida = 10

func _ready():
	barra_de_vida.max_value = vida
	barra_de_vida.value = vida

func _physics_process(delta):
	if is_dead: return 
	
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if levando_hit or atacando:
		velocity.x = 0
	else:
		if ray.is_colliding():
			direction *= -1
			ray.target_position.x *= -1 
			$Sprite2D.flip_h = (direction > 0)
			
		velocity.x = direction * SPEED
		animation.play("run")
		
	move_and_slide()

func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_dead:
		atacando = true
		tocar_ataque()

func _on_attack_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		atacando = false # O player fugiu!

func tocar_ataque():
	if is_dead or levando_hit or not atacando: return
	
	animation.play("attack")
	await get_tree().create_timer(0.4).timeout # Tempo do "golpe"
	
	if atacando and not is_dead and not levando_hit:
		var corpos = attack_area.get_overlapping_bodies()
		for corpo in corpos:
			if corpo.is_in_group("player") and corpo.has_method("take_damage"):
				corpo.take_damage(DANO_INIMIGO)

func take_damage(amount: int):
	if is_dead: return
	vida -= amount
	barra_de_vida.value = vida
	if vida <= 0:
		die()
	else:
		levando_hit = true
		animation.play("hit")

func die():
	is_dead = true
	velocity = Vector2.ZERO
	$CollisionShape2D.set_deferred("disabled", true)
	animation.play("death")

func _on_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name == "death":
		queue_free()
	elif anim_name == "hit":
		levando_hit = false
	elif anim_name == "attack":
		if atacando: 
			tocar_ataque() # Continua batendo se o player não correu
