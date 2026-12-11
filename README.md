# NJ GP v2.0 — Painel de testes para os teus jogos (Roblox)

Painel compacto, **mobile-first**, inspirado no layout do ksx's Panel v4.0.4 do vídeo, mas feito do zero, em Luau, **só para testar os teus próprios jogos**.

Não tem antiban, não tem bypass, não tem loadstring dentro do código, não é cheat universal.

## Visual novo (v2.0)

- **Pequenininho pra celular:** painel de 330×250, texto 12–13, botões de 30px — não cobre a tela do telefone.
- **Pretinho meio transparente:** fundo preto com transparência 0.25, detalhe roxo, cantos arredondados.
- **Tudo rolável:** sidebar e todas as abas rolam — nada fica preso ou cortado, rola até Animações, Emphasis, etc.
- **Entrada com notificação:** ao executar aparece um toast **"💀 NJ GP entrou"**, toca um sonzinho, espera ~1,5s e o painel abre.
- **Minimizar:** o "–" esconde o painel e mostra um **botãozinho redondo "💀" no lado da tela**. Toca nele e o painel volta; "–" de novo esconde. RightShift (PC) também abre/fecha.

## O que tem

- **Início:** Fly, NoClip, Invisible, ESP, CtrlClickTP, Selfie, Teleport: Spawn, Reset Personagem, Flashback (Salvar/Voltar + auto-save a cada 10s)
  - **CtrlClickTP:** PC segura Ctrl e clica; no celular é só tocar no mapa (o toque já é o clique).
  - **Selfie:** câmera na frente do rosto; desligar restaura a câmera normal.
- **Personagem:** Walk Speed (16–200), Jump Power (50–500), Fly Speed (10–150), **Homem-Aranha** (sobe parede quando anda encostado nela), **Magnet** (puxa coisas soltas até ~20 studs), **Furacão** (gira as coisas soltas ao teu redor), **Virar Monstro** (cresce ~2,5x + corre mais rápido), Reset Speed/Jump
- **Target:** lista de jogadores (rola junto com a aba); clica num jogador para selecionar.
  - **Teleport p/ selecionado:** espera o personagem do alvo, tenta até 3x, avisa se não conseguir.
  - **Spectate:** a câmera segue o alvo e continua seguindo mesmo se ele respawnar; desligar volta pra ti.
  - **Grudar / Montar:** **Na cabeça** (fica em cima da cabeça do alvo), **Nas costas (mochila)**, **Seguir** (anda atrás dele), **Soltar**. Desgruda sozinho se o alvo sair.
- **Animações:** Spin, Anim Speed (1–5), **painel de emotes** com todos os emotes padrão do Roblox — Wave, Dance, Dance 2, Dance 3, Cheer, Laugh, Point, Sit, Sleep, Bow, Salute, Clap — mais botão **Parar emote**.
  - **Auto Piano:** teclado com 7 teclas (C D E F G A B) + **Auto Play: C-E-G-C**.
- **Emphasis:** Grow (+) / Shrink (−) / Reset (1x) do tamanho, via BodyScale (só R15; em R6 não faz nada e não dá erro).
- **Mais:** Teleports rápidos (edita os `Vector3` no código p/ os pontos do teu mapa) e **Gravity** (0–300, padrão 196.2).
- **Sobre:** sobre o painel.

## O que foi arrumado na v2.0 (bugs da v1.1)

- **Teleport p/ jogador:** agora espera o personagem do alvo existir, verifica se ele está vivo, tenta até 3 vezes e avisa se falhar. Antes falhava silencioso quando o alvo estava respawnando.
- **Spectate:** agora é um loop que mantém a câmera no alvo — antes era uma atribuição única que se perdia no respawn do alvo ou na troca de alvo.
- **Todos os botões:** auditados um por um — cada handler re-busca o personagem/humanoid/root na hora (nunca guarda personagem morto), tudo dentro de `pcall`, nada quebra o painel se uma função falhar.
- **Fly no celular:** agora usa o joystick do celular (`Humanoid.MoveDirection`) + pulo pra subir. Antes só funcionava bem com WASD de PC.
- **Slider:** arrastar funciona com toque também, não só com mouse.
- **Painel de emotes:** agora é rolável — antes os últimos emotes ficavam cortados.

## Funções do KSX puladas de propósito

- **JerkOff e FaceBang:** conteúdo sexualizado, não entram aqui.
- **Fling / Bring em outros jogadores:** empurrar ou puxar outros jogadores sem consentimento é griefing, não entra aqui.
- **Antiban / undetectable:** evasão de ban, não entra aqui.

## Loadstring (pra mandar pro povo testar)

Copia e cola só isso no Delta, dentro do teu jogo, em servidor privado:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/jeanvicen/linha-morta/main/NJ_GP.lua"))()
```

O link foi verificado: responde 200 e baixa as 1.225 linhas da v2.0. Se o código for atualizado no GitHub, o mesmo loadstring já pega a versão nova.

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
