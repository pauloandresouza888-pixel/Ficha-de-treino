# 🟢 PASSO A PASSO para iniciantes — Assistente Escavadeira

> Feito para quem nunca fez nada parecido. Só precisa clicar.

---

## ✅ PARTE 1 — Instalar (uma vez só)

**Paso 1.** Baixe o arquivo do assistente:
- Clique no link: **https://github.com/pauloandresouza888-pixel/Ficha-de-treino/raw/arena/713cf269-ficha-de-treino/assistente-escavadeira/Assistente-Escavadeira-Windows.zip**
- Vai baixar um arquivo `.zip` na sua pasta **Downloads**

**Paso 2.** Descompacte o arquivo:
- Vá na pasta **Downloads**
- Clique **direito** no `Assistente-Escavadeira-Windows.zip`
- Clique em **Extrair Tudo** → **Extrair**
- Vai abrir uma pasta chamada `assistente-escavadeira`

**Paso 3.** Instale:
- Entre nessa pasta
- Dê **dois cliques** em **`INSTALAR.bat`**
- Se o Windows avisar *"Windows protegeu seu computador"*:
  clique em **Mais informações** → **Executar mesmo assim**
- Espere a instalação terminar (aparece **[OK]** em tudo)
- O painel (um site) vai abrir sozinho — **isso é correto!**

> 💡 Guarde a pasta e o ínite **Assistente Escavadeira** que foi criado na sua
> Área de Trabalho. Toda vez que quiser usar, é só dar **2 cliques** nele.

---

## 🎮 PARTE 2 — Criar o jogo (todas as vezes que quiser)

**Paso 4.** Deixe aberto:
- o **site/painel** que abriu (a aba do navegador)
- a **janela preta** do assistente (não feche ela!)

**Paso 5.** Abra o **Roblox Studio**:
- Clique em **Baseplate** (cria um jogo novo)

**Paso 6.** Conecte o assistente no Studio:
- Na barra de cima (aba **Plugins**), clique no botão **ASSISTENTE**
- Na primeira vez o Studio pergunta se pode usar internet → clique em **Allow**

**Paso 7.** Peça o jogo:
- Volte ao **site/painel**
- Clique em **⭐ CRIAR JOGO COMPLETO**
- Espere 2~3 segundos e olhe a listinha preta (o log) — ela mostra o que foi criado

**Paso 8.** Jogue:
- Volte ao Studio e aperte **▶ Play** (botão verde no topo)
- O jogo da escavadeira aparece! 🚜

---

## 🕹️ Controles do jogo

| Tecla | O que faz |
|---|---|
| `W` | andar pra frente |
| `S` | andar pra trás |
| `A` / `D` | girar a máquina |
| `Q` / `E` | levantar / abaixar o braço |
| `R` / `F` | abrir / fechar a concha |
| `Espaço` | freio de mão |

**Objetivo:** baixe a concha rente ao chão (ganha dinheiro 💰), depois despeje
perto do caminhão caçamba (ganha bônus!):

---

## ❌ Se algo der errado

| Problema | Solução |
|---|---|
| O site não abre mais | Dê 2 cliques no ícone **Assistente Escavadeira** na Área de Trabalho |
| Diz "porta 5000 em uso" | Tudo bem — o assistente já está rodando. Abra `http://localhost:5000` |
| Não acha o botão ASSISTENTE no Studio | Reinicie o Studio. Ainda não aparece? Rode o `INSTALAR.bat` de novo |
| Pediu permissão no Studio | Clique em **Allow** |
| O log do painel fica vermelho | O site mostra o erro — mande uma foto/print do erro |
| Quer começar do zero | Aperte **⭐ CRIAR JOGO COMPLETO** de novo (ele recria tudo) |

---

## 🧹 Como desinstalar

Apague a pasta `%LOCALAPPDATA%\AssistenteEscavadeira`, os 2 arquivos
`Plugin.lua` e `EscavadeiraBuilder.lua` de `Documentos\Roblox\Plugins`, o
arquivo `assistente_blender.py` da pasta de add-ons do Blender e o atalho da
Área de Trabalho. Pronto, sumiu.
