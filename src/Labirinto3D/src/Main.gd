extends Node3D

# 1 = parede, 0 = caminho, S = inicio, E = saida
var mapa = [
    "111111111",
    "1S0010001",
    "111010101",
    "100010101",
    "101110101",
    "100000101",
    "101111101",
    "1000000E1",
    "111111111"
]
var jogador: CharacterBody3D
var mensagem: Label
var inicio = Vector3(1, 0.35, 1)
var saida = Vector3(7, 0.35, 7)
var venceu = false

func material(cor: Color) -> StandardMaterial3D:
    var m = StandardMaterial3D.new()
    m.albedo_color = cor
    return m

func caixa(pos: Vector3, tamanho: Vector3, cor: Color, colisao: bool):
    var corpo = StaticBody3D.new()
    add_child(corpo)
    corpo.position = pos
    var visual = MeshInstance3D.new()
    var malha = BoxMesh.new()
    malha.size = tamanho
    visual.mesh = malha
    visual.material_override = material(cor)
    corpo.add_child(visual)
    if colisao:
        var forma = CollisionShape3D.new()
        var bloco = BoxShape3D.new()
        bloco.size = tamanho
        forma.shape = bloco
        corpo.add_child(forma)

func _ready():
    caixa(Vector3(4, -0.15, 4), Vector3(9, 0.3, 9), Color("d8d8d8"), true)
    for z in range(mapa.size()):
        for x in range(mapa[z].length()):
            if mapa[z][x] == "1":
                caixa(Vector3(x, 0.45, z), Vector3(1, 0.9, 1), Color("4478ad"), true)
    caixa(Vector3(7, 0.015, 7), Vector3(0.85, 0.03, 0.85), Color("35c65c"), false)
    jogador = CharacterBody3D.new()
    add_child(jogador)
    jogador.position = inicio
    var esfera = MeshInstance3D.new()
    var malha = SphereMesh.new()
    malha.radius = 0.3
    malha.height = 0.6
    esfera.mesh = malha
    esfera.material_override = material(Color("f5b52e"))
    jogador.add_child(esfera)
    var forma = CollisionShape3D.new()
    var bola = SphereShape3D.new()
    bola.radius = 0.3
    forma.shape = bola
    jogador.add_child(forma)
    var camera = Camera3D.new()
    add_child(camera)
    camera.position = Vector3(4, 12, 10)
    camera.look_at(Vector3(4, 0, 4))
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.size = 11.5
    camera.current = true
    var luz = DirectionalLight3D.new()
    add_child(luz)
    luz.rotation_degrees = Vector3(-60, -30, 0)
    luz.shadow_enabled = true
    var ambiente = WorldEnvironment.new()
    ambiente.environment = Environment.new()
    ambiente.environment.background_mode = Environment.BG_COLOR
    ambiente.environment.background_color = Color("242b35")
    ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    ambiente.environment.ambient_light_color = Color.WHITE
    ambiente.environment.ambient_light_energy = 0.65
    add_child(ambiente)
    var tela = CanvasLayer.new()
    add_child(tela)
    mensagem = Label.new()
    tela.add_child(mensagem)
    mensagem.position = Vector2(20, 15)
    mensagem.add_theme_font_size_override("font_size", 23)
    mensagem.text = "LABIRINTO 3D | WASD ou setas | R: reiniciar"

func _physics_process(_delta):
    if Input.is_physical_key_pressed(KEY_R):
        jogador.position = inicio
        venceu = false
        mensagem.text = "LABIRINTO 3D | WASD ou setas | R: reiniciar"
    if venceu:
        return
    var direcao = Vector3.ZERO
    if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
        direcao.z -= 1
    if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
        direcao.z += 1
    if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
        direcao.x -= 1
    if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
        direcao.x += 1
    jogador.velocity = direcao.normalized() * 2.5
    jogador.move_and_slide()
    if jogador.position.distance_to(saida) < 0.45:
        venceu = true
        mensagem.text = "VOCE VENCEU! Pressione R para jogar novamente."
