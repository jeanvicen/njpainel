# NJ GP v3.5 💀

Painel compacto para celular, preto semi-transparente e vermelho.
Só poderes do **teu próprio personagem** — funciona via Delta em
qualquer jogo, porque mexe só no teu personagem (coisas do cliente).
Não mexe no mapa nem nos outros jogadores.

## Como usar

No Delta, cola só isso e aperta Execute:

```
loadstring(game:HttpGet("https://raw.githubusercontent.com/jeanvicen/linha-morta/main/NJ_GP.lua"))()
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
- **Invisível, voar, velocidade, pulo, atravessar parede e
  Homem-Aranha** mexem só no teu personagem, por isso funcionam
  em qualquer jogo via Delta.
- **Super Pulo**: se o jogo resetar o `JumpPower`/`JumpHeight`
  no servidor a cada respawn, o painel reaplica o valor salvo
  no respawn — mas se o jogo ficar resetando o tempo todo, o
  pulo pode voltar ao normal.

## Teste local (v3.5)

Testado com Luau 0.749 real + mock do Roblox
(`/tmp/njgp-test/`): **112 PASS / 0 FAIL** — todos os botões
ligados e desligados, voo com joystick, **voo seguindo a direção
da câmera (desce olhando para baixo, sobe olhando para cima, reto
olhando para frente, para o lado com o joystick, paira sem
joystick)**, voo sobrevivendo ao respawn, sliders, **Super Pulo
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
respawn.
O mock não simula física real nem servidor de jogo — o teste
final dentro do jogo continua sendo no celular.
