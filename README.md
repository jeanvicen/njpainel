# NJ GP v2.3 — Painel de testes para os teus jogos (Roblox)

Painel compacto, **mobile-first**, inspirado no layout do ksx's Panel v4.0.4 do vídeo, mas feito do zero, em Luau, **só para testar os teus próprios jogos**.

Não tem antiban, não tem bypass, não tem loadstring dentro do código, não é cheat universal.

## Visual (v2.3: preto + vermelho, tudo em português)

- **Pequenininho pra celular:** painel de 330×250, texto 12–13, botões de 30px — não cobre a tela do telefone.
- **Pretinho meio transparente + vermelho:** fundo preto com transparência 0.25, detalhe **vermelho #E50914** (antes era roxo), cantos arredondados.
- **Tudo em português:** todas as abas e botões em pt-BR (Voar, Invisível, Atravessar Paredes, Espectar, Alvo, Ênfase, Velocidade, Força do Pulo, Gravidade, Girar, etc.). Só os nomes dos serviços do Roblox e "ESP" continuam em inglês, porque são termos do próprio Roblox.
- **Tudo rolável:** sidebar e todas as abas rolam — nada fica preso ou cortado.
- **Tela de carregamento (v2.3):** ao executar aparece uma tela preta de tela cheia com caveira 💀 grande, título **"NJ GP"** em vermelho, **"@0neajx"** embaixo, barra de carregamento vermelha e "Carregando..." com bolinhas animadas (~2.5s). Depois a tela some, aparece o toast **"💀 NJ GP entrou"** e toca um **sinal alto de "ligou"** (stinger de terror + som interno do Roblox), e o painel abre.
- **Minimizar:** o "–" esconde o painel e mostra um **botão redondo "💀" (48×48, caveira grande, anel vermelho) no canto inferior direito, logo acima do botão de pular** — não cobre o pular nem o joystick. Toca nele e o painel volta; "–" de novo esconde. RightShift (PC) também abre/fecha.

## O que tem

- **Início:** Voar, Atravessar Paredes, Invisível, ESP, Ctrl+Clique p/ Teleportar, Selfie, Teleportar: Spawn, Resetar Personagem, Flashback (Salvar/Voltar + auto-save a cada 10s)
  - **Ctrl+Clique p/ Teleportar:** PC segura Ctrl e clica; no celular é só tocar no mapa (o toque já é o clique).
  - **Selfie:** câmera na frente do rosto; desligar restaura a câmera normal.
- **Personagem:** Velocidade (16–200), Força do Pulo (50–500), Velocidade de Voo (10–150), **Homem-Aranha**, **Magnet**, **Furacão**, **Virar Monstro**, **Robô Gigante**, **Modo IA / Piloto Automático**, Resetar Velocidade / Pulo
  - **Homem-Aranha (v2.1):** encosta na parede, gruda nela, sobe um pouco e depois anda NA parede. A câmera inclina/muda como se estivesse na parede. Quando sai da parede (ou desliga), tudo volta ao normal e a gravidade continua normal.
  - **Magnet (v2.1):** puxa as coisas soltas do mapa (partes sem ancora) até ~25 studs, com cache e força maior.
  - **Furacão (v2.1):** gira as coisas soltas ao teu redor num círculo de ~8 studs.
  - **Virar Monstro (v2.1):** efeito de transformação (som + cresce aos poucos até 2,5x), corpo PRETO, corre mais rápido. Visível pros outros (BodyScale + HumanoidDescription).
  - **Robô Gigante (novo):** puxa até 12 partes soltas do mapa e gruda elas em volta de ti como armadura. Tu controla o robô andando normal. Desligar devolve as partes pro lugar.
  - **Modo IA / Piloto Automático (v2.2, refeito com PathfindingService):** o personagem anda sozinho — calcula um caminho até o jogador mais perto (desvia de paredes sozinho, sem ficar preso) e anda waypoint por waypoint; quando chega perto do amigo, **fica perto dele** (antes, na v2.1, ele vagueava pra longe ao chegar). Sem ninguém por perto, vagueia sozinho. Se o pathfinding falhar, anda direto com MoveTo. Desligou, para onde está e tu controla normal. Anda no chão, sem voar.
- **Alvo:** lista de jogadores (rola junto com a aba); clica num jogador para selecionar.
  - **Teleportar p/ selecionado:** espera o personagem do alvo, tenta até 3x, avisa se não conseguir.
  - **Espectar:** a câmera segue o alvo e continua seguindo mesmo se ele respawnar; desligar volta pra ti.
  - **Grudar / Montar:** **Na cabeça** (fica em cima da cabeça do alvo), **Nas costas (mochila)**, **Seguir** (anda atrás dele), **Soltar**. Desgruda sozinho se o alvo sair.
  - **Virar Fantasma 👻 (novo):** tu vira fantasma (meio transparente) e entra DENTRO do alvo, grudado nele. Se ele morre, tu morre junto; quando ele respawna, tu respawna junto e continua grudado. **Só para quando tu desligar no botão** — nunca para sozinho. Se o alvo sair do jogo, o modo continua ligado esperando tu escolher outro jogador.
  - **Avatar (novo):** **Copiar avatar do mais próximo** — copia o avatar do jogador mais perto (roupa, rosto, cabelo, acessórios e animações via HumanoidDescription) e os outros jogadores te veem igual a ele. **Voltar ao meu avatar** restaura o teu.
- **Animações:** Girar, Velocidade da Animação (1–5), **painel de emotes** (rolável) e **Auto Piano**.
  - **Emotes (v2.1, IDs corrigidos):** o set grátis padrão do Roblox são só 7 emotes — Wave, Dance, Dance 2, Dance 3, Cheer, Laugh, Point — os IDs da v2.0 estavam errados (Dance estava com o ID do Cheer, Laugh com o ID do Dance etc.) e foram corrigidos com os valores do próprio script Animate do Roblox. Mais 6 variantes de dança do mesmo script. Toca via Humanoid:PlayEmote (que os outros jogadores veem) e, se falhar, toca a animação local. Botão **Parar emote**.
  - **Auto Piano (v2.1):** teclado completo com 8 teclas brancas (C D E F G A B C2) + **4 músicas prontas**: Parabéns, Ode à Alegria, Brilha Brilha e Jingle Bells. Auto Play toca Parabéns.
- **Ênfase:** **slider Tamanho 0,5x–3,0x** (com casas decimais) + botões **Pequeno 0.5x / Normal 1x / Gigante 3x** + Crescer (+) / Encolher (−) / Reset (1x). **v2.2: agora usa o `Model:ScaleTo` oficial do Roblox como método principal (funciona R6 E R15)**, mais BodyScale + HumanoidDescription (R15). O tamanho replica pro servidor — os outros jogadores veem. Rótulo "Tamanho atual: 1.50x" mostra o tamanho na hora. Reaplica no respawn.
- **Mais:** Teletransportes rápidos (edita os `Vector3` no código p/ os pontos do teu mapa), **Gravidade** (0–300, padrão 196.2) e **Sons de Terror** (v2.3).
  - **Sons de Terror (v2.3):** botão **"Sons de Terror: ON/OFF"**. Ligado, toca um som de terror em loop ("Scary Ambience", ID público 1835337424) preso no teu personagem (HumanoidRootPart), volume 5, alcance ~60 studs — **os outros jogadores perto de ti escutam o som vindo de ti**, porque o teu personagem é replicado pro servidor. Desligado, o som para e é destruído. Se tu respawnar com o som ligado, ele recria no personagem novo.
- **Sobre:** sobre o painel.

## Teste local v2.3 — 107 PASS, 0 FAIL

Testado de verdade, não só olhado: baixei o **Luau oficial 0.749** (github.com/luau-lang/luau) e rodei o NJ_GP.lua dentro de um harness com mocks do Roblox (game, workspace, Players, Humanoid, Camera, eventos, PathfindingService, Model:ScaleTo, etc.) em `/tmp/njgp-test/`. O harness liga e desliga cada toggle e confere o efeito e a limpeza.

**Passou (107 checks):** tudo da v2.2 (97 checks, sem regressão) **mais os 10 novos da v2.3:** **tela de carregamento** (existe, some depois da entrada, mostra "NJ GP" e "@0neajx"), **Sons de Terror** (som criado no HumanoidRootPart, loop ligado, volume 5, tocando, ID 1835337424; desligar destrói; respawn recria no personagem novo) e **painel na versão v2.3**.

**O que o teste local NÃO prova (honesto):** não foi rodado dentro do Roblox de verdade (não há Roblox Studio nesta VM). O mock não simula física real, posse de rede (network ownership), latência, nem o servidor do jogo. Ou seja: os botões, os estados on/off, as limpezas e a lógica estão provados; o comportamento dentro de um jogo real (principalmente Magnet/Furacão/Robô, que mexem em partes do mapa) ainda precisa do teste do Jean no celular.

## Limites honestos (lê isso)

- **Sons de Terror — os outros escutam?** O som fica dentro do teu personagem, que é replicado pro servidor, então quem está perto (até ~60 studs) escuta o som vindo de ti — **nos teus jogos, onde tu controla o áudio**. Em jogo de fora o servidor pode mutar o asset ou limitar o som. E o ID usado é um asset público ("Scary Ambience", 1835337424, citado em várias listas de IDs de terror); se o Roblox mutar ou remover esse asset um dia, o som só não toca — o painel não quebra (tudo em pcall). O sinal de entrada usa o "Horror Jumpscare" (6754147732), mesma ressalva.
- **Tamanho / Monstro / Avatar:** usam `Model:ScaleTo` + BodyScale + HumanoidDescription, que replicam pro servidor e os outros jogadores veem — **na maioria dos jogos**. Alguns jogos resetam a escala ou o avatar no servidor (script do jogo); nesses, nenhum painel consegue segurar o tamanho. Não é 100% garantido em todo jogo.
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
3. Aparece a tela de carregamento "NJ GP" com @0neajx, depois "💀 NJ GP entrou" com o sinal alto e o painel abre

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
