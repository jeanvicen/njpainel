# NJ GP v2.1 — Painel de testes para os teus jogos (Roblox)

Painel compacto, **mobile-first**, inspirado no layout do ksx's Panel v4.0.4 do vídeo, mas feito do zero, em Luau, **só para testar os teus próprios jogos**.

Não tem antiban, não tem bypass, não tem loadstring dentro do código, não é cheat universal.

## Visual (v2.0/v2.1)

- **Pequenininho pra celular:** painel de 330×250, texto 12–13, botões de 30px — não cobre a tela do telefone.
- **Pretinho meio transparente:** fundo preto com transparência 0.25, detalhe roxo, cantos arredondados.
- **Tudo rolável:** sidebar e todas as abas rolam — nada fica preso ou cortado, rola até Animações, Emphasis, etc.
- **Entrada com notificação:** ao executar aparece um toast **"💀 NJ GP entrou"**, toca um sonzinho, espera ~1,5s e o painel abre.
- **Minimizar:** o "–" esconde o painel e mostra um **botãozinho redondo "💀" no lado da tela**. Toca nele e o painel volta; "–" de novo esconde. RightShift (PC) também abre/fecha.

## O que tem

- **Início:** Fly, NoClip, Invisible, ESP, CtrlClickTP, Selfie, Teleport: Spawn, Reset Personagem, Flashback (Salvar/Voltar + auto-save a cada 10s)
  - **CtrlClickTP:** PC segura Ctrl e clica; no celular é só tocar no mapa (o toque já é o clique).
  - **Selfie:** câmera na frente do rosto; desligar restaura a câmera normal.
- **Personagem:** Walk Speed (16–200), Jump Power (50–500), Fly Speed (10–150), **Homem-Aranha**, **Magnet**, **Furacão**, **Virar Monstro**, **Robô Gigante**, **Modo IA / Piloto Automático**, Reset Speed/Jump
  - **Homem-Aranha (v2.1):** encosta na parede, gruda nela, sobe um pouco e depois anda NA parede. A câmera inclina/muda como se estivesse na parede. Quando sai da parede (ou desliga), tudo volta ao normal e a gravidade continua normal.
  - **Magnet (v2.1):** puxa as coisas soltas do mapa (partes sem ancora) até ~25 studs, com cache e força maior.
  - **Furacão (v2.1):** gira as coisas soltas ao teu redor num círculo de ~8 studs.
  - **Virar Monstro (v2.1):** efeito de transformação (som + cresce aos poucos até 2,5x), corpo PRETO, corre mais rápido. Visível pros outros (BodyScale + HumanoidDescription).
  - **Robô Gigante (novo):** puxa até 12 partes soltas do mapa e gruda elas em volta de ti como armadura. Tu controla o robô andando normal. Desligar devolve as partes pro lugar.
  - **Modo IA / Piloto Automático (novo):** o personagem anda sozinho — segue o jogador mais perto (até 30 studs) e, sem ninguém por perto, vagueia pelo mapa. Desvia de parede com raycast (não fica preso). Anda no chão com Humanoid:MoveTo, sem voar. Desligou, tu controla normal.
- **Target:** lista de jogadores (rola junto com a aba); clica num jogador para selecionar.
  - **Teleport p/ selecionado:** espera o personagem do alvo, tenta até 3x, avisa se não conseguir.
  - **Spectate:** a câmera segue o alvo e continua seguindo mesmo se ele respawnar; desligar volta pra ti.
  - **Grudar / Montar:** **Na cabeça** (fica em cima da cabeça do alvo), **Nas costas (mochila)**, **Seguir** (anda atrás dele), **Soltar**. Desgruda sozinho se o alvo sair.
  - **Virar Fantasma 👻 (novo):** tu vira fantasma (meio transparente) e entra DENTRO do alvo, grudado nele. Se ele morre, tu morre junto; quando ele respawna, tu respawna junto e continua grudado. **Só para quando tu desligar no botão** — nunca para sozinho. Se o alvo sair do jogo, o modo continua ligado esperando tu escolher outro jogador.
  - **Avatar (novo):** **Copiar avatar do mais próximo** — copia o avatar do jogador mais perto (roupa, rosto, cabelo, acessórios e animações via HumanoidDescription) e os outros jogadores te veem igual a ele. **Voltar ao meu avatar** restaura o teu.
- **Animações:** Spin, Anim Speed (1–5), **painel de emotes** (rolável) e **Auto Piano**.
  - **Emotes (v2.1, IDs corrigidos):** o set grátis padrão do Roblox são só 7 emotes — Wave, Dance, Dance 2, Dance 3, Cheer, Laugh, Point — os IDs da v2.0 estavam errados (Dance estava com o ID do Cheer, Laugh com o ID do Dance etc.) e foram corrigidos com os valores do próprio script Animate do Roblox. Mais 6 variantes de dança do mesmo script. Toca via Humanoid:PlayEmote (que os outros jogadores veem) e, se falhar, toca a animação local. Botão **Parar emote**.
  - **Auto Piano (v2.1):** teclado completo com 8 teclas brancas (C D E F G A B C2) + **4 músicas prontas**: Parabéns, Ode à Alegria, Brilha Brilha e Jingle Bells. Auto Play toca Parabéns.
- **Emphasis:** **slider Tamanho 0,5x–3,0x** (com casas decimais) + botões **Pequeno 0.5x / Normal 1x / Gigante 3x** + Grow (+) / Shrink (−) / Reset (1x). Muda BodyScale + HumanoidDescription (só R15; em R6 não faz nada e não dá erro). O tamanho replica pro servidor — os outros jogadores veem.
- **Mais:** Teleports rápidos (edita os `Vector3` no código p/ os pontos do teu mapa) e **Gravity** (0–300, padrão 196.2).
- **Sobre:** sobre o painel.

## Teste local v2.1 — 90 PASS, 0 FAIL

Testado de verdade, não só olhado: baixei o **Luau oficial 0.749** (github.com/luau-lang/luau) e rodei o NJ_GP.lua dentro de um harness com mocks do Roblox (game, workspace, Players, Humanoid, Camera, eventos, etc.) em `/tmp/njgp-test/`. O harness liga e desliga cada toggle e confere o efeito e a limpeza.

**Passou (90 checks):** load/toast/painel; Fly on/off (BodyVelocity + joystick); NoClip on/off; Invisible on/off; ESP on/off; Spin on/off; CtrlClickTP on/off; Selfie on/off; Flashback; Teleport Spawn; sliders Walk Speed/Jump Power/Fly Speed/Gravity/Anim Speed; Teleport p/ jogador; Spectate on/off + sobrevive ao respawn do alvo; Grudar cabeça/costas/seguir/soltar; **Fantasma** (entra no alvo, morre junto, respawna junto, continua ligado, troca de alvo, só para no botão); **Tamanho** (slider 2.375x, presets 3x/0.5x/1x, HumanoidDescription); **Monstro** (2.5x, preto, volta ao normal); **Homem-Aranha** (sobe, fica de costas, câmera muda, sai da parede, desliga); **Magnet/Furacão** on/off; **Emotes** (PlayEmote + fallback + parar); **Piano** (teclas + melodia Parabéns); **Clone de avatar** (copia e volta); **Robô Gigante** (gruda, segue, desmonta); **Piloto Automático** (segue, vagueia, desvia de parede, para); respawn com Fly/Invisible/Fantasma ligados; minimizar/botão redondo/fechar.

**Bugs achados e corrigidos pelo teste:**
1. **Emotes com IDs errados (v2.0):** Dance/Cheer/Laugh/Dance 2/Dance 3 estavam com IDs trocados ou inventados; Sit/Sleep/Bow/Salute/Clap nem são emotes padrão do Roblox. Corrigidos com os IDs do Animate oficial.
2. **Fly não sobrevivia ao respawn:** o BodyVelocity morria com o personagem velho e o loop não recriava. Agora o respawn reaplica o Fly.
3. **Desligar travava se o personagem estivesse morto:** os caminhos de OFF usavam `getRoot()`/`getHumanoid()`, que esperam o personagem existir. Criado `getCharacterNow()`/`getHumanoidNow()` (sem espera) e usado em todo OFF/limpeza.
4. **Seguir (follow) medido errado no teste:** o ponto de seguimento fica a ~5 studs do alvo — o teste media a distância até o alvo. Corrigido o teste, o comportamento estava certo.

**O que o teste local NÃO prova (honesto):** não foi rodado dentro do Roblox de verdade (não há Roblox Studio nesta VM). O mock não simula física real, posse de rede (network ownership), latência, nem o servidor do jogo. Ou seja: os botões, os estados on/off, as limpezas e a lógica estão provados; o comportamento dentro de um jogo real (principalmente Magnet/Furacão/Robô, que mexem em partes do mapa) ainda precisa do teste do Jean no celular.

## Limites honestos (lê isso)

- **Tamanho / Monstro / Avatar:** usam BodyScale + HumanoidDescription, que replicam pro servidor e os outros jogadores veem — **na maioria dos jogos**. Alguns jogos resetam a escala ou o avatar no servidor (script do jogo); nesses, nenhum painel consegue segurar o tamanho. Não é 100% garantido em todo jogo.
- **Magnet / Furacão / Robô Gigante:** o cliente só consegue mover parte do mapa que ele tem posse de rede (network ownership). Nos TEUS jogos tu controla isso (as partes podem ser tuas); em jogo dos outros o servidor pode ignorar e a parte volta pro lugar.
- **Emotes:** o set grátis do Roblox são só os 7 emotes acima. Emotes comprados do catálogo têm IDs próprios e precisam ser do jogador.
- **Piloto Automático:** só segue/vagueia/desvia de parede. NÃO é auto-farm de Blox Fruits, não procura fruta, não dirige barco, não sobe rank — nenhum script genérico sabe jogar um jogo específico, e isso seria trapaça em jogo dos outros.
- **Física e toque:** o teste foi com mocks; no celular de verdade pode aparecer diferença de sensibilidade (joystick, toque no slider). Se algum botão falhar no jogo, anota o nome exato do botão e o que aconteceu.

## Funções do KSX puladas de propósito

- **JerkOff e FaceBang:** conteúdo sexualizado, não entram aqui.
- **Fling / Bring em outros jogadores:** empurrar ou puxar outros jogadores sem consentimento é griefing, não entra aqui.
- **Antiban / undetectable:** evasão de ban, não entra aqui.
- **Agarrar/jogar outros jogadores:** não entra (o Monstro não agarra ninguém).

## Loadstring (pra mandar pro povo testar)

Copia e cola só isso no Delta, dentro do teu jogo, em servidor privado:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jeanvicen/linha-morta/main/NJ_GP.lua"))()
```

Se o código for atualizado no GitHub, o mesmo loadstring já pega a versão nova.

## Como usar no Roblox Studio (recomendado)

1. Abre o teu jogo no Roblox Studio
2. Vai em `StarterPlayer > StarterPlayerScripts`
3. Insere um `LocalScript`
4. Apaga tudo dentro dele e cola o conteúdo de `NJ_GP.lua` inteiro
5. Aperta Play (F5) para testar

## Como usar com o Delta (só nos teus jogos, servidor privado)

1. Entra no teu jogo, num servidor privado só teu
2. Abre o Delta, cola o loadstring acima e aperta Execute
3. Aparece "💀 NJ GP entrou", toca o som e o painel abre

## Editar os teleports

No arquivo, procura por `checkpoints` e muda os `Vector3.new(x, y, z)` para os pontos do teu mapa:

```lua
local checkpoints = {
	{"Spawn", Vector3.new(0, 10, 0)},
	{"Ponto 1", Vector3.new(50, 10, 0)},
	{"Ponto 2", Vector3.new(-50, 10, 0)},
	{"Ponto 3", Vector3.new(0, 10, 50)},
}
```

## Regra

Use somente nos teus jogos e em servidor privado. Não use em jogos de outras pessoas.
