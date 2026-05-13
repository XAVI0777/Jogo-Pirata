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
	add_to_group("inimigo") # Garante que o player detecte ele
	barra_de_vida.max_value = vida
	barra_de_vida.value = vida
	
	# Conexão automática do sinal de animação via código para evitar erro no Editor
	if not animation.animation_finished.is_connected(_on_animation_animation_finished):
		animation.animation_finished.connect(_on_animation_animation_finished)

func _physics_process(delta):
	if is_dead: return 
	
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if levando_hit or atacando:
		velocity.x = move_toward(velocity.x, 0, SPEED)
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
		atacando = false

func tocar_ataque():
	# Se o inimigo morreu ou está levando hit, ele para de atacar
	if is_dead or levando_hit or not atacando: return
	
	animation.play("attack")
	
	# Espera o momento exato do impacto na animação
	await get_tree().create_timer(0.4).timeout 
	
	# Checa novamente se ainda pode dar dano (segurança)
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
		# O sinal _on_animation_animation_finished vai resetar o levando_hit

func die():
	if is_dead: return # Evita chamar a morte duas vezes
	is_dead = true
	
	# Para o inimigo imediatamente
	velocity = Vector2.ZERO
	
	# Desativa colisões para o player não ficar "tropeçando" no corpo
	$CollisionShape2D.set_deferred("disabled", true)
	attack_area.set_deferred("monitoring", false)
	
	# Toca a animação de morte
	animation.play("death")
	
	# SEGURANÇA: Se a animação de morte demorar ou o sinal falhar, 
	# o inimigo será removido após 2 segundos de qualquer jeito.
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree():
		queue_free()

func _on_animation_animation_finished(anim_name: StringName) -> void:
	if anim_name == "death":
		queue_free()
	elif anim_name == "hit":
		levando_hit = false
	elif anim_name == "attack":
		# Se o player ainda estiver na área, ataca de novo
		if atacando and not is_dead:
			tocar_ataque()
