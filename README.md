# NJ GP v1.1 — Painel de testes para os teus jogos (Roblox Studio)

Painel inspirado no layout do ksx's Panel v4.0.4 do vídeo, mas feito do zero, em Luau, **só para testar os teus próprios jogos**.

Não tem antiban, não tem bypass, não tem loadstring externo, não é cheat universal.

## O que tem

- **Início:** Fly, NoClip, Invisible, ESP (jogadores + NPCs do teu jogo), Teleport: Spawn, Reset Personagem, jogadores online e data
  - **CtrlClickTP:** com o toggle ligado, segura Ctrl e clica no mapa para teleportar o teu personagem para lá
  - **Selfie:** camera na frente do rosto para foto / teste de camera; desligar restaura a camera normal
  - **Flashback:** botão Salvar guarda a posição atual, botão Voltar retorna a ela; a posição também é salva automaticamente a cada 10 segundos
- **Personagem:** Walk Speed (16 a 200), Jump Power (50 a 500), Fly Speed (10 a 150), reset
- **Target:** clica num jogador para selecionar; **Teleport** para o selecionado e **Spectate** (camera segue o jogador selecionado; desligar volta para o teu personagem)
- **Animations:** Spin, Anim Speed (1 a 5), emotes Wave / Dance / Cheer / Laugh / Point / Sit
  - **Auto Piano:** teclado com 7 teclas (C D E F G A B), cada uma toca um tom (som interno do Roblox, com pcall); botão **Auto Play** toca a sequência C-E-G-C
- **Emphasis:** Grow (+) / Shrink (-) / Reset (1x) do tamanho do personagem, via BodyScale (só R15, com pcall; em R6 não faz nada)
- **More:** Teleports rápidos — edita os `Vector3` no código para os pontos do teu mapa — e **Gravity** (0 a 300, padrão 196.2)
- **About:** sobre o painel

Tecla **RightShift** abre / fecha o painel. Arrasta pela barra de cima. X fecha, - minimiza.

## Funções do KSX puladas de propósito

- **JerkOff e FaceBang:** conteúdo sexualizado, não entram aqui.
- **Fling / Bring em outros jogadores:** empurrar ou puxar outros jogadores sem consentimento é griefing, não entra aqui.
- **Antiban / undetectable:** evasão de ban, não entra aqui.

## Como usar no Roblox Studio (recomendado)

1. Abre o teu jogo no Roblox Studio
2. Vai em `StarterPlayer > StarterPlayerScripts`
3. Insere um `LocalScript`
4. Apaga tudo dentro dele e cola o conteúdo de `NJ_GP.lua` inteiro
5. Aperta Play (F5) para testar

## Como usar com o Delta (só nos teus jogos, servidor privado)

1. Entra no teu jogo, num servidor privado só teu
2. Abre o Delta, cola o conteúdo de `NJ_GP.lua` e aperta Execute
3. O painel abre na tela

## Como mandar para o povo testar nos teus jogos

O código em si (`NJ_GP.lua`) é um script para colar no Roblox Studio ou no Delta. Ele **não** é um link `loadstring` — o NJ GP não baixa nada da internet, e isso é de propósito, por segurança.

Para o povo testar, o caminho é:

1. **Publica o NJ GP num repositório teu no GitHub** (o pai vai escolher um repo que tu não usa e colocar o código lá) — ex.: `jeanvicen/nj-gp`, com `NJ_GP.lua` e este `README.md`.
2. **Manda o link do repositório** para quem vai testar, junto com estas instruções: abrir o link, copiar o `NJ_GP.lua`, colar no Delta e executar **dentro do teu jogo, em servidor privado**.
3. **Ou, melhor ainda, embute o painel no teu jogo:** cola o código num `LocalScript` em `StarterPlayerScripts` no Roblox Studio e publica o jogo. Aí quem entrar no teu jogo já vê o painel, sem precisar colar nada.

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
