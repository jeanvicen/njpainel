# NJ GP v3.3 💀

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
2. Toca um sinal alto e aparece "💀 NJ GP entrou"
3. O painel abre. O botão **"–"** esconde o painel e deixa só uma
   caveirinha redonda perto do botão de pular — aperta ela e o
   painel volta. No PC, RightShift também abre/fecha.

## Abas (só 1: Poderes — Visão e Avatar agora ficam dentro de Poderes)

### Poderes
- **Voar** — voa **na direção que a câmera olha**: joystick para
  frente e ele voa para onde tu está olhando — olhando para baixo,
  **desce**; olhando para cima, **sobe**; olhando para frente, vai
  reto. Joystick para os lados voa para os lados. Botão de pular dá
  um empurrão extra para cima. Vai e volta suave (aceleração
  gradual), inclina para frente enquanto voa e tem um balanço leve
  — não fica duro, os outros jogadores veem o voo. Slider de
  velocidade de voo.
- **Velocidade** — slider 16–250 + botões Normal 16 / Rápido 100 /
  Muito Rápido 200.
- **Super Pulo** — slider 50–500 + botões Normal 50 / Alto 200 /
  Super 400.
- **Atravessar Paredes** — atravessa paredes e pisos; volta ao
  normal ao desligar.
- **Homem-Aranha** — gruda na **parede e no teto** e anda na
  superfície. Empurrando para dentro da parede, ele **sobe**
  (escala a parede); empurrando para o lado, anda ao longo dela.
  A câmera inclina junto. Quando acaba a superfície, ele sai
  sozinho e a gravidade continua normal.
- **Invisível** — some para **todos os jogadores**: corpo, rosto
  e acessórios ficam com transparência 1. Volta ao normal ao
  desligar ou ao respawnar.
- **Tamanho** — slider 0.5x–3x + botões Normal 1x / Gigante 3x.
  Usa o `ScaleTo` oficial do Roblox (R6 e R15) + BodyScale, então
  os outros jogadores veem o tamanho mudar.
- **Gravidade** — slider 0–300.
- **Sons de Terror** — toca um som de terror em loop no teu
  personagem; quem estiver perto escuta. Desliga para parar.
- **Ver Jogadores (ESP)** — marca **todos os jogadores do mapa**:
  Highlight vermelho no corpo + placa em cima da cabeça com o
  **nome, a distância em studs e a vida**, visível de longe.
  Atualiza sozinho quando alguém entra, sai ou morre.
- **Copiar avatar do mais próximo** — copia o avatar do jogador
  mais perto (até 50 studs): roupa, rosto, cabelo, acessórios,
  cores do corpo e animações, **peça por peça, direto no teu
  personagem** — e os outros jogadores te veem igual a ele.
  O botão "Voltar ao meu avatar" restaura o teu avatar original.

### Por que o copiar avatar agora funciona (v3.3)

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

## Limites honestos

- **Tamanho e copiar avatar** dependem do servidor do jogo: se o
  jogo resetar a escala ou o avatar no servidor, nenhum painel
  consegue segurar. Funciona na maioria dos jogos.
- **Sons de Terror** para os outros jogadores: o som fica dentro
  do teu personagem, que é replicado — alcance de ~60 studs.
  Em jogo de fora o servidor pode mutar o asset.
- **Invisível, voar, velocidade, pulo, atravessar parede e
  Homem-Aranha** mexem só no teu personagem, por isso funcionam
  em qualquer jogo via Delta.

## Teste local (v3.3)

Testado com Luau 0.749 real + mock do Roblox
(`/tmp/njgp-test/`): **89 PASS / 0 FAIL** — todos os botões
ligados e desligados, voo com joystick, **voo seguindo a direção
da câmera (desce olhando para baixo, sobe olhando para cima, reto
olhando para frente, para o lado com o joystick, paira sem
joystick)**, voo sobrevivendo ao respawn, sliders, Homem-Aranha
na parede e no teto, invisível (partes + rosto + acessório),
tamanho via ScaleTo, ESP com nome/distância/vida, **clone de
avatar peça por peça (camisa, calça, rosto, cores e acessório do
amigo, voltar ao avatar original, e não faz nada sem ninguém
perto)**, sons de terror, loading, caveira e respawn.
O mock não simula física real nem servidor de jogo — o teste
final dentro do jogo continua sendo no celular.
