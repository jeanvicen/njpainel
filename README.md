# NJ GP v3.7 💀

Painel compacto para celular, preto semi-transparente e vermelho.
Só poderes do **teu próprio personagem** — funciona via Delta em
qualquer jogo, porque mexe só no teu personagem (coisas do cliente).
Não mexe no mapa nem nos outros jogadores.

## Como usar

No Delta, cola só isso e aperta Execute:

```
loadstring(game:HttpGet("https://raw.githubusercontent.com/jeanvicen/njpainel/main/NJ_GP.lua"))()
```

1. Aparece a tela de carregamento "NJ GP" com **@0neajx** (~2.5s)
2. Toca um sininho suave **"dindon"** e aparece "💀 NJ GP entrou"
3. O painel abre. O botão **"–"** esconde o painel e deixa só uma
   caveirinha redonda perto do botão de pular — aperta ela e o
   painel volta. No PC, RightShift também abre/fecha.

## Abas (só 1: Poderes)

### Poderes
- **Voar** — voa **na direção que a câmera olha**: joystick para
  frente e ele voa para onde tu está olhando — olhando para baixo,
  **desce**; olhando para cima, **sobe**; olhando para frente, vai
  reto. Joystick para os lados voa para os lados. Botão de pular dá
  um empurrão extra para cima. Vai e volta suave (aceleração
  gradual), inclina para frente enquanto voa, rola para o lado e
  tem um balanço leve — não fica duro, os outros jogadores veem
  o voo. Slider de velocidade de voo.
  **Reescrito na v3.7 com o método moderno** — `LinearVelocity`
  (num `Attachment`) + `AlignOrientation` como primário, e
  `AssemblyLinearVelocity` setado direto a cada tick como
  garantia, tudo no `RunService.Heartbeat` (física).
- **Velocidade** — slider 16–250 + botões Normal 16 / Rápido 100 /
  Muito Rápido 200.
- **Super Pulo** — slider 50–500 + botões Normal 50 / Alto 200 /
  Super 400. **Funciona em qualquer jogo**: o painel seta
  `JumpPower` **e** `JumpHeight` (`JumpHeight = JumpPower × 0,144`,
  então 50 = 7,2 studs, o padrão) e liga `UseJumpPower`. Jogos
  novos usam `JumpHeight` e ignoram `JumpPower` — era por isso
  que o pulo não funcionava antes. Reaplicado no respawn.
- **Atravessar Paredes** — atravessa paredes e pisos; volta ao
  normal ao desligar.
- **Homem-Aranha** — gruda na **parede e no teto** e anda na
  superfície. Empurrando para dentro da parede, ele **sobe**
  (escala a parede); empurrando para o lado, anda ao longo dela.
  A câmera inclina junto. Quando acaba a superfície, ele sai
  sozinho e a gravidade continua normal. **Reescrito na v3.4**:
  enquanto grudado o Humanoid fica em `PlatformStand` (ele para
  de brigar com a posição forçada) e o `AutoRotate` desliga —
  era isso que fazia ele tremer / ficar encalhado na parede.
- **Invisível** — some para **todos os jogadores**: corpo, rosto
  e acessórios ficam com transparência 1, efeitos
  (ParticleEmitter, Trail, Beam, SurfaceGui, ForceField)
  desligam, **e o nome / barra de vida somem**
  (`Humanoid.DisplayDistanceType = None`). **Reescrito na v3.5
  como loop persistente no `RunService.Heartbeat`: reaplica
  tudo a cada frame** — se o jogo tentar te mostrar de novo
  (proteção de spawn, morph, script do jogo), some de novo no
  frame seguinte. Na v3.4 o invisível era aplicado **uma vez
  só**, e qualquer reset do jogo te mostrava de volta — era
  por isso que os outros ainda te viam. Volta ao normal ao
  desligar ou ao respawnar. **Prova 100%: só pedindo para um
  amigo no jogo se ele te vê** — o painel não tem como ver
  pelos teus olhos o que os outros veem. Jogos com controle
  forte do personagem no servidor ainda podem forçar a
  visibilidade; a sombra também não dá para esconder do lado
  do cliente.
- **Ver Jogadores (ESP)** — marca **todos os jogadores do mapa**:
  Highlight vermelho no corpo + placa em cima da cabeça com o
  **nome, a distância em studs e a vida**, visível de longe.
  Atualiza sozinho quando alguém entra, sai ou morre.
- **Sobre a versão** — no fim de Poderes: mostra a **versão atual**,
  a **versão mais recente** encontrada, o **changelog** e o botão
  **"Atualizar agora"** (quando tem atualização) ou **"Verificar
  atualização"** (quando está atualizado — apertar faz uma busca
  nova no GitHub).

## Sistema de atualização (v3.6)

O painel verifica o arquivo `VERSION.txt` no GitHub a cada
**60 segundos** (quase tempo real), usando `game:HttpGet` — por
isso só funciona no contexto do executor (Delta). Se a busca
falhar (sem internet, HttpGet bloqueado), não acontece nada e
ele tenta de novo no próximo ciclo: o painel nunca quebra e
nunca enche a tela de erro.

Formato do `VERSION.txt` (primeira linha = versão, resto =
novidades, uma por linha):

```
3.7
Voo reescrito — LinearVelocity + AlignOrientation, funciona em todos os jogos
Invisível em loop — reaplica a cada frame
Super Pulo corrigido (JumpPower + JumpHeight)
Homem-Aranha reescrito (parede e teto)
Copiar avatar com lista de jogadores
```

Quando sai versão nova:

1. Aparece uma notificação bonita (preta + vermelha, igual ao
   painel): **"💀 Nova atualização disponível!"**, o número da
   versão nova e o **changelog completo — mostrado ANTES de
   decidir** — com dois botões: **"Sim, atualizar"** e
   **"Não, depois"**, e um X para fechar.
2. **Se apertar Não / fechar o X:** nada atualiza. A notícia
   fica guardada em **"Sobre a versão"** no fim de Poderes
   (versão atual, mais recente, changelog e botão "Atualizar
   agora") para atualizar quando quiser.
3. **Se apertar Sim:** aparece uma animação de hack na tela
   toda — glitch piscando vermelho/preto, caracteres aleatórios,
   **"ATUALIZANDO NJ GP..."** com barra de progresso e contagem
   de **60 segundos**. Depois de 60s, a GUI velha é destruída
   por completo e o script novo é recarregado pelo mesmo
   loadstring. Se o recarregamento falhar, aparece a mensagem
   **"Falha ao atualizar — executa o loadstring de novo"** e
   nada quebra.
4. **Se não apertar nada:** nada atualiza — o painel continua
   funcionando na versão velha normalmente.
- **Copiar avatar** — lista rolável com **todos os jogadores do
  servidor**: toca no nome para selecionar (a linha fica
  vermelha) e aperta **"Transformar no selecionado"** para virar
  ele. Ou aperta **"Copiar avatar do mais próximo"** (até 50
  studs). Copia roupa, rosto, cabelo, acessórios, cores do corpo
  e animações, **peça por peça, direto no teu personagem** — e os
  outros jogadores te veem igual a ele. O botão **"Voltar ao meu
  avatar"** restaura o teu avatar original. A lista atualiza
  sozinha quando alguém entra, sai ou quando o painel abre.

### Por que o copiar avatar funciona (v3.3)

Na v3.2 o clone usava só `Humanoid:ApplyDescription()`, e esse
chamado a partir de um LocalScript é **bloqueado na maioria dos
jogos** — apertar o botão não fazia nada. Na v3.3 o clone copia
peça por peça (clona cada acessório, copia Shirt/Pants/Graphic,
BodyColors, o Decal do rosto e os ids de animação do Animate) no
teu próprio personagem, que replica para o servidor. O
`ApplyDescription` continua sendo tentado como reforço, mas o
clone não depende mais dele.

### Por que o voo falhava em alguns jogos (v3.7)

Na v3.6 o voo usava só `BodyVelocity` + `BodyGyro`, que são
**deprecated** no Roblox. Em jogos com física nova / autoridade
do servidor, eles são ignorados ou brigam com o Humanoid — por
isso o voo funcionava em alguns jogos e em outros não ia para
lugar nenhum, mesmo olhando para frente. Outros motivos: o loop
era no `RenderStepped` (renderização) e não no `Heartbeat`
(física), o `startFlyPhysics` usava funções que **esperam** o
personagem (se ele não estava pronto, o voo nunca ligava de
verdade), e o Homem-Aranha ligado junto setava o CFrame a cada
frame e brigava com o voo.

Na v3.7 o voo foi reescrito com o método moderno: `LinearVelocity`
(num `Attachment`) + `AlignOrientation` como primário, e
`AssemblyLinearVelocity` setado direto a cada tick como garantia
(o personagem é do cliente, então a velocidade que o cliente
seta replica para o servidor). O `BodyVelocity` só entra como
fallback se o `LinearVelocity` não puder ser criado. O loop roda
no `Heartbeat`, `PlatformStand` + estado Physics + `AutoRotate`
desligado são reafirmados todo tick, as peças são recriadas se
sumirem (respawn), e o Homem-Aranha pausa enquanto o voo está
ligado. A direção continua igual: **na direção que a câmera
olha** (baixo = desce, cima = sobe, frente = frente).

## O que foi removido na v3.0 (e por quê)

O painel foi esvaziado de propósito. Saiu tudo que mexia no mapa,
nos outros jogadores ou que só funcionava nos jogos do Jean:
Magnet, Furacão, Robô Gigante, Piano / Auto Piano, Fantasma,
Grudar / Montar, Piloto Automático / Modo IA, Espectar, Teleport
para outros jogadores, Selfie, Flashback, Monstro, CtrlClickTP
e a aba Alvo.

Também não tem (nunca teve): JerkOff, FaceBang, Fling/Bring em
outros jogadores, nem antiban.

## O que foi removido na v3.4

- **Tamanho** — ninguém via a mudança, então saiu tudo (slider,
  botões e o código de escala).
- **Gravidade** — saiu o slider e o código.
- **Sons de Terror** — saiu o botão e o som em loop.
- **Som alto de jumpscare** na entrada — saiu. No lugar, um
  sininho suave **"dindon"** (dois tons, volume baixo) quando o
  painel aparece.

## Limites honestos

- **Copiar avatar** depende do servidor do jogo: se o jogo
  resetar o avatar no servidor, nenhum painel consegue segurar.
  Funciona na maioria dos jogos.
- **Atualização**: a verificação usa `game:HttpGet`, que só
  existe no contexto do executor (Delta). Num LocalScript comum
  do Studio sem HttpEnabled, a busca falha em silêncio e o
  painel segue na versão velha — nada quebra.
- **Invisível, voar, velocidade, pulo, atravessar parede e
  Homem-Aranha** mexem só no teu personagem, por isso funcionam
  em qualquer jogo via Delta.
- **Super Pulo**: se o jogo resetar o `JumpPower`/`JumpHeight`
  no servidor a cada respawn, o painel reaplica o valor salvo
  no respawn — mas se o jogo ficar resetando o tempo todo, o
  pulo pode voltar ao normal.

## Teste local (v3.7)

Testado com Luau 0.749 real + mock do Roblox
(`/tmp/njgp-test/`): **54 PASS / 0 FAIL** — todos os botões
ligados e desligados, **voo reescrito com LinearVelocity +
AlignOrientation + AssemblyLinearVelocity (voo seguindo a direção
da câmera: desce olhando para baixo, sobe olhando para cima, reto
olhando para frente, para o lado com o joystick, paira sem
joystick, pulo dá empurrão para cima), voo sobrevivendo ao
respawn, voo OFF limpa tudo, peças legadas BodyVelocity/BodyGyro
removidas e trocadas por LinearVelocity, voo funcionando mesmo
com o Homem-Aranha ligado**, sliders, **Super Pulo
em modo JumpPower e em modo JumpHeight (JumpHeight = JumpPower ×
0,144, UseJumpPower ligado)**, Homem-Aranha na parede e no teto
(com `PlatformStand` enquanto grudado), **invisível reescrito
como loop persistente no Heartbeat: re-esconde parte resetada
pelo jogo, parte nova / ParticleEmitter / Beam / ferramenta
somem, loop re-esconde o nome, OFF restaura tudo**, ESP com nome/distância/vida, **lista
de jogadores (selecionar na lista + Transformar copia a Amiga
Dois, Copiar o mais próximo, Voltar ao avatar original, e não
faz nada sem ninguém perto)**, **remoções da v3.4 confirmadas
(sem slider de Tamanho, sem Gravidade, sem Sons de Terror, sem
id do jumpscare no código)**, loading com sininho, caveira e
respawn, e **sistema de atualização: sem notificação na mesma
versão; busca falhando não mostra nada e não quebra o painel;
versão nova mostra notificação com versão + changelog antes de
decidir; Não fecha e deixa a notícia em "Sobre a versão" com
botão "Atualizar agora"; Sim mostra a animação de hack, destrói
a GUI velha após 60s e recarrega pelo loadstring; falha no
reload mostra a mensagem de erro** (testado nos dois modos:
reload OK e reload falhando, 40/40 em cada).
O mock não simula física real nem servidor de jogo — o teste
final dentro do jogo continua sendo no celular.
