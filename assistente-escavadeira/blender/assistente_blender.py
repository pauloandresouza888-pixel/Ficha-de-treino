"""
Assistente Escavadeira - ADDON do Blender
Cria modelos 3D (escavadeira estilizada) no Blender a partir dos comandos do painel web.

INSTALACAO:
1. Abra o Blender -> Edit > Preferences > Add-ons > Install...
2. Selecione este arquivo (assistente_blender.py)
3. Ative o addon "Assistente Escavadeira"
4. Na aba lateral (N) > aba "Assistente" > clique em "Conectar"
"""
import bpy
import json
import urllib.request
import threading
import time

SERVER = "http://localhost:5000"
POLL_SECONDS = 2


# ---------- helpers ----------
def _limpar():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)


def _parte(nome, loc, esc, cor, tipo='CUBE'):
    if tipo == 'CUBE':
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    elif tipo == 'CYL':
        bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.5, depth=1, location=loc)
    elif tipo == 'SPH':
        bpy.ops.mesh.primitive_uv_sphere_add(radius=0.5, location=loc)
    obj = bpy.context.active_object
    obj.name = nome
    obj.scale = esc
    mat = bpy.data.materials.new(nome + "_mat")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*cor, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.6
        bsdf.inputs["Roughness"].default_value = 0.4
    obj.data.materials.append(mat)
    return obj


def criar_escavadeira_blender():
    """Monta uma escavadeira simples com primitivas."""
    _limpar()
    amarelo = (0.95, 0.7, 0.05)
    cinza = (0.15, 0.15, 0.15)

    _parte("Chassi", (0, 0, 0.8), (4.0, 2.4, 1.2), amarelo)
    _parte("Cabine", (-1.2, 0, 2.0), (1.6, 2.0, 1.6), amarelo)
    _parte("Vidro", (-1.2, 0, 2.2), (1.4, 1.8, 1.0), (0.5, 0.8, 1.0))

    # esteiras
    for y in (1.3, -1.3):
        _parte("Esteira", (0, y, 0.5), (4.4, 0.7, 1.0), cinza)
        for x in (-1.6, -0.5, 0.6, 1.7):
            _parte("Roda", (x, y * 1.35, 0.5), (0.9, 0.25, 0.9), (0.3, 0.3, 0.3), 'CYL')

    # braco
    _parte("Braco1", (2.6, 0, 2.2), (2.8, 0.5, 0.5), amarelo)
    _parte("Braco2", (4.6, 0, 1.4), (2.2, 0.45, 0.45), amarelo)
    _parte("Concha", (6.0, 0, 0.9), (1.4, 1.3, 0.8), cinza)

    # chao de referencia
    _parte("Chao", (0, 0, -0.05), (16, 16, 0.1), (0.35, 0.55, 0.25))

    # camera + luz
    bpy.ops.object.camera_add(location=(12, -12, 8), rotation=(1.1, 0, 0.8))
    bpy.context.scene.camera = bpy.context.active_object
    bpy.ops.object.light_add(type='SUN', location=(6, -6, 12))

    print("[Assistente] Escavadeira criada no Blender!")


def criar_caminhao_blender():
    _limpar()
    verde = (0.1, 0.5, 0.25)
    _parte("Chassi", (0, 0, 1.0), (6.0, 2.4, 1.0), verde)
    _parte("Cabine", (-2.2, 0, 2.2), (2.0, 2.2, 1.8), verde)
    _parte("Cacamba", (1.5, 0, 2.0), (4.0, 2.4, 1.6), (0.4, 0.4, 0.4))
    for y in (1.4, -1.4):
        for x in (-2.0, 0.5, 1.8):
            _parte("Roda", (x, y, 0.6), (1.1, 0.4, 1.1), (0.1, 0.1, 0.1), 'CYL')
    bpy.ops.object.camera_add(location=(14, -14, 9), rotation=(1.1, 0, 0.8))
    bpy.context.scene.camera = bpy.context.active_object
    bpy.ops.object.light_add(type='SUN', location=(6, -6, 12))
    print("[Assistente] Caminhao criado no Blender!")


# ---------- loop de comandos ----------
_conectado = False


def _poll():
    global _conectado
    while _conectado:
        try:
            with urllib.request.urlopen(SERVER + "/api/blender/poll", timeout=5) as r:
                data = json.loads(r.read().decode("utf-8"))
            for cmd in data.get("comandos", []):
                acao = cmd.get("acao", "")
                if acao == "criar_modelo_blender":
                    # executa na thread principal do Blender
                    bpy.app.timers.register(criar_escavadeira_blender, first_interval=0.1)
                    _ack("Modelo de escavadeira criado no Blender!")
                elif acao == "criar_caminhao_blender":
                    bpy.app.timers.register(criar_caminhao_blender, first_interval=0.1)
                    _ack("Caminhao criado no Blender!")
        except Exception as e:
            pass  # servidor offline, tenta de novo
        time.sleep(POLL_SECONDS)


def _ack(msg):
    try:
        req = urllib.request.Request(
            SERVER + "/api/blender/ack",
            data=json.dumps({"msg": msg}).encode("utf-8"),
            headers={"Content-Type": "application/json"},
        )
        urllib.request.urlopen(req, timeout=5)
    except Exception:
        pass


# ---------- painel lateral ----------
class ASSISTENTE_PT(bpy.types.Panel):
    bl_label = "Assistente Escavadeira"
    bl_idname = "ASSISTENTE_PT_painel"
    bl_space_type = 'VIEW_3D'
    bl_region_type = 'UI'
    bl_category = "Assistente"

    def draw(self, context):
        layout = self.layout
        layout.label(text="Conecte no assistente local:", icon='LINKED')
        if not _conectado:
            layout.operator("assistente.conectar", text="Conectar", icon='PLAY')
        else:
            layout.operator("assistente.desconectar", text="Desconectado (clique)", icon='PAUSE')
            layout.label(text="Aguardando comandos...", icon='WAITING')
        layout.separator()
        layout.operator("assistente.criar_escavadeira", text="Criar escavadeira 3D", icon='MESH_CUBE')


class ASSISTENTE_CONECTAR(bpy.types.Operator):
    bl_idname = "assistente.conectar"
    bl_label = "Conectar"

    def execute(self, context):
        global _conectado
        if not _conectado:
            _conectado = True
            t = threading.Thread(target=_poll, daemon=True)
            t.start()
            _ack("Blender conectado ao assistente!")
            self.report({'INFO'}, "Conectado ao assistente!")
        return {'FINISHED'}


class ASSISTENTE_DESCONECTAR(bpy.types.Operator):
    bl_idname = "assistente.desconectar"
    bl_label = "Desconectar"

    def execute(self, context):
        global _conectado
        _conectado = False
        self.report({'INFO'}, "Desconectado.")
        return {'FINISHED'}


class ASSISTENTE_CRIAR(bpy.types.Operator):
    bl_idname = "assistente.criar_escavadeira"
    bl_label = "Criar escavadeira"

    def execute(self, context):
        criar_escavadeira_blender()
        return {'FINISHED'}


classes = (ASSISTENTE_PT, ASSISTENTE_CONECTAR, ASSISTENTE_DESCONECTAR, ASSISTENTE_CRIAR)


def register():
    for c in classes:
        bpy.utils.register_class(c)


def unregister():
    global _conectado
    _conectado = False
    for c in reversed(classes):
        bpy.utils.unregister_class(c)


if __name__ == "__main__":
    register()
