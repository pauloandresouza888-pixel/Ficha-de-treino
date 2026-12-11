# 🚜 Assistente Escavadeira — Roblox Studio + Blender

Um **app para Windows** que mexe no seu notebook ao vivo: você aperta um botão (ou
escreve um pedido) e ele cria o jogo de **escavadeira com terra realista e máquinas**
direto no **Roblox Studio** e modelos no **Blender**. Sem programar, **sem precisar
de Python** — roda nativo no Windows.

## 🔗 Baixar (link direto)

**👉 [Baixar ASSISTENTE ESCAVADEIRA (.zip)](https://github.com/pauloandresouza888-pixel/Ficha-de-treino/raw/arena/713cf269-ficha-de-treino/assistente-escavadeira/Assistente-Escavadeira-Windows.zip)**

> Alternativas: [página de downloads (Releases)](https://github.com/pauloandresouza888-pixel/Ficha-de-treino/releases/tag/v1.0) ·
> [ZIP de tudo (branch)](https://github.com/pauloandresouza888-pixel/Ficha-de-treino/archive/refs/heads/arena/713cf269-ficha-de-treino.zip)

## 🖱️ Instalar (2 cliques)

1. **Baixe** o `.zip` pelo link acima
2. **Descompacte** (clique direito → *Extrair Tudo*)
3. **Clique 2 vezes** em **`INSTALAR.bat`**

Pronto! O instalador sozinho:
- ✅ instala o app em `%LOCALAPPDATA%\AssistenteEscavadeira`
- ✅ instala o **plugin no Roblox Studio** (Documentos\Roblox\Plugins)
- ✅ instala e ativa o **addon no Blender** (se o Blender estiver instalado)
- ✅ cria o ícone **Assistente Escavadeira** na Área de Trabalho
- ✅ abre o painel em `http://localhost:5000`

A partir de então é só clicar no ícone da Área de Trabalho.

## 🚀 Criar seu jogo em 3 passos

1. Abra o **Roblox Studio** e clique no botão **ASSISTENTE** na barra de plugins
   (na primeira vez clique em **Allow** nos pedidos de HTTP)
2. No painel, clique em **⭐ CRIAR JOGO COMPLETO**
3. Aperte **▶ Play** no Studio e jogue!

Você também pode pedir por texto: *"cria uma escavadeira azul"*, *"cria o terreno"*,
*"cria o caminhão caçamba"*...

## 📦 O que tem dentro

```
Assistente-Escavadeira/
├── INSTALAR.bat           ← duplo clique = instala tudo (Windows)
├── iniciar.bat            ← roda sem instalar (modo rápido)
├── instalar.ps1           ← instalador (PowerShell nativo)
├── servidor.ps1           ← cérebro do assistente (PowerShell nativo)
├── static/index.html      ← painel com botões e log ao vivo
├── roblox/
│   ├── Plugin.lua         ← plugin do Roblox Studio (recebe os comandos)
│   └── EscavadeiraBuilder.lua ← cria o jogo (terreno, escavadeira, caminhão...)
├── blender/
│   └── assistente_blender.py  ← addon do Blender (modelos 3D)
├── server.py              ← versão alternativa em Python (opcional)
└── README.md
```

## 🎮 O jogo que ele cria

- ⛰️ **Terreno realista** — ilha de terra com morros, grama, pedras e vale de escavação
- 🚜 **Escavadeira** completa — chassi, cabine, esteiras, braço articulado e concha
- 🚛 **Caminhão caçamba** para despejar a terra
- 🌳 **Cenário** — árvores, cones de segurança, spawn
- 💰 **Sistema de jogo** — escave (concha rente ao chão) e despeje na caçamba = dinheiro,
  com HUD na tela

### Controles no jogo

| Tecla | Ação |
|---|---|
| `W A S D` | mover (`A`/`D` giram a máquina) |
| `Q` / `E` | levantar / abaixar o braço |
| `R` / `F` | abrir / fechar a concha |
| `Espaço` | freio de mão |

## 🎨 Blender (opcional)

O instalador já copia e ativa o addon. No Blender: lateral (**N**) → aba
**Assistente** → **Conectar** → e no painel web clique em **🎨 Modelo no Blender**.
Para levar pro Roblox: *File → Export → FBX/OBJ* e importe no Studio
(**Asset Manager → Import 3D**).

## ❓ Problemas?

- **"A porta 5000 já está em uso"** → o assistente já está rodando; abra
  `http://localhost:5000`
- **"Roblox desconectado"** → confirme que clicou no botão **ASSISTENTE** no Studio
  e aceitou os *HTTP requests*
- **Ícone não foi criado** → abra direto:
  `%LOCALAPPDATA%\AssistenteEscavadeira\servidor.ps1`
- **Blender não recebe comandos** → rode `INSTALAR.bat` de novo com o Blender fechado,
  ou ative o addon manualmente em *Preferences → Add-ons*
- **Quer a versão Python** (desenvolvedores): `python server.py` na pasta

## 🔒 Segurança

O assistente roda **só na sua máquina** (`127.0.0.1`), aceita comandos apenas do seu
próprio painel e do plugin que **você** instalou. Nada sai da sua rede local.
