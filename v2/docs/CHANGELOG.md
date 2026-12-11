# Changelog — Full Dive Tech v2 (Unity)

## Jogo 0.19.0 — Primeira Pessoa — 10/12/2026
- Jogabilidade so em primeira pessoa: entra no mapa ja nos olhos do
  personagem, sem alternar pra terceira pessoa.
- Mouse olha livre e fica capturado; so solta com menu/dialogo ou
  campo de texto, e recaptura sozinho ao fechar o menu, clicar ou
  voltar o foco.
- Olhando pra baixo ve o proprio corpo, sem cabeca/pescoco na tela;
  olhando pra cima nao ve mais nick/barra/escudo acima da cabeca.
- Andar/correr/virar/pular/strafe e combate preservados (clique
  esquerdo ataca, Tab mira, hotkeys 1-6); HUD, hotbar, mapa e
  minimapa intocados.

## Jogo 0.18.9 — Pulo reconstruido — 10/12/2026
- Pernas no ar refeitas: joelhos fechados, sem pose de perereca/sapo.
- Clips derivados dos CC0 do projeto (subida/queda/pouso), sem agachamento
  profundo nem squash de pouso; altura 1,35 m e gravidade assimetrica.
- Subida vira queda pela velocidade vertical real; pausa pos-pouso 0,08 s
  (era 1 s) e pouso cancelavel pelo movimento.
- Corrida aprovada, mapa, minimapa e HUD intocados.

## Jogo 0.18.3 — HP/MP/XP limpo — 10/12/2026
- Conjunto HP/MP/XP/level limpo igual a referencia: painel escuro
  translucido arredondado, sem moldura ornamental, nome uma vez,
  Lv + XP em cima, HP verde, MP azul, STA discreta.
- Sem sobrepor a hotbar; funcionalidades, minimapa e mapa intocados.

## Jogo 0.18.2 — Hotbar e XP — 10/12/2026
- Hotbar bonitinha igual a foto, com espacamento e selecionado ciano.
- XP junto do level/HP/MP.

## Jogo 0.18.1 — Hotbar estilizada — 10/12/2026
- Hotbar estilizada na raiz, minimapa intocado.

## Jogo 0.18.0 — Raiz: HUD, camera e movimento — 10/12/2026
- Overlay removido; chat fora do HUD existente e sem bloco permanente de controles.
- Camera ajustada no prefab; movimentacao com peso e animacao pela velocidade real.
- Passada visual que derrubava o FPS revertida/tetada; mapa intocado.

## Jogo 0.17.0 — Nova Base Unity — 09/12/2026
- Base Unity/OpenMMORPG (MIT) em canal e instalacao proprios do v2,
  separados do Full Dive Tech antigo (Godot), que continua intacto.
- Criacao de personagem, mundo e sistemas prontos; primeira fatia visual:
  grama tapete baixo denso com vento e flores, chao painterly vivo e ceu
  mais claro, rumo a referencia.
