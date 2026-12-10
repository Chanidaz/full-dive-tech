# Changelog

## Jogo 0.17.0 — Nova Base Unity — 09/12/2026
- Nova base Unity/OpenMMORPG (MIT) pelo mesmo Full Dive Tech, com o mesmo
  sistema de atualizacao automatica. Criacao de personagem, mundo e sistemas
  prontos, rodando liso na RX 580 (128 fps de media medidos na prova).
- Primeira fatia visual rumo a referencia: grama tapete baixo denso com
  vento e flores, chao painterly vivo e ceu mais claro.
- Versoes Godot anteriores continuam instaladas para rollback.

## Prova Godot (nao publicada) — Terra Viva — 08/12/2026
- Resposta ao veredito da v0.16 ("ceu top, agora do ceu pra baixo"):
  ceu aprovado preservado; chao refeito organico e vivo em tudo —
  grama menor/densa/macia no vento, flores, pedras facetadas, lajes
  irregulares, grama invadindo o caminho, canteiros e jardins, copas
  irregulares com raizes, casas acabadas em todas as faces, ponte com
  tabuas estreitas, torii de pedra com hera e banner, lanternas acesas.

## Jogo 0.16.0 — Ceu Vivo — 08/12/2026
- Resposta ao feedback na foto da v0.15 ("nem parece que tem shaders"):
  cumulus grandes e fofas no horizonte, ceu azul vivo, sol quente com
  contraste, campo esmeralda com manchas de sol, grama mais alta e
  clara no vento, folhagem com clusters de luz/sombra, agua com
  reflexo mais forte. Diferenca inconfundivel na mesma vista da praca.

## Jogo 0.15.0 — Luz Viva — 08/12/2026
- Visual recriado no espirito do Complementary Shaders Reimagined
  (Minecraft) com codigo proprio no Godot, sem copiar o shaderpack:
  sol quente, sombras macias, ceu azul profundo, nevoa azulada,
  color grading vibrante, grama/copas no vento, agua com reflexo
  de ceu e brilho, nuvens fofas.

## Jogo 0.14.2 — Grama Shader — 08/12/2026
- Grama com shader por cima da base rudimentar (ideia do Vinicios, estilo
  shader de Minecraft): variacao de cor por ruido no mundo, rajadas de
  vento clareando faixas e balancando os tufos na mesma fase, raiz
  escura/ponta clara, brilho de borda, transicao suave grama/caminho.
  Shader muda cor/luz/movimento, nao cria geometria nova.
- Nome do protagonista criado junto do personagem: campo na criacao,
  HUD com nome + Lv, salvo; padroes Renji (masculino) e Yuna (feminino).

## Jogo 0.14.1 — Capa de Tecido — 08/12/2026
- Capa refeita: tecido com fisica simples (grade de pontos) preso nos
  ombros, caimento e ondulacao, voa ao correr e balanca no ataque.
  Acabou a caixa azul com barra dourada.
- HUD limpo como a referencia: retrato + Lv + HP/MP inferior esquerdo,
  missao superior esquerdo, minimapa redondo, hotbar 5 slots de itens,
  dicas de tecla inferior direito.
- Paleta/iluminacao vivas anime: ceu azul, saturacao, grama verde viva,
  sakura rosa forte. Sem o vale gigante da arte conceitual.

## Jogo 0.14.0 — Rio e Espada — 08/12/2026
- Rio fundo de verdade: 1,77 m no centro (antes 1,17 m numa faixa estreita,
  a natacao quase nunca engatava), agua no peito, animacao de nadar e
  velocidade de nado maior que andar.
- Espada empunhada: lamina pra frente/cima presa a mao direita, animacao
  Sword_Attack no ataque e Sword_Idle em repouso, visivel em 1a/3a pessoa.
- Hotbar estilo Minecraft: 9 slots numerados de ITENS (espada, pocao, capa),
  1-9/roda seleciona, botao direito usa, Tab coloca item no slot. Magia,
  soco e rolar continuam em teclas proprias fora da hotbar.
- Tela inicial: titulo, Jogar, Criar personagem, personagens padrao
  masculino/feminino (skip), Configuracoes e Sair, com a vila ao fundo.
- Playtest jogando na RX 580 (--fd-play): criacao, moradores em horarios
  diferentes, casa, menu/rebind, rio nadando, slime e Rei Gelatina.

## Gerenciador 0.3.0 — Abertura a prova de erro — 08/12/2026
- Janela abre antes de qualquer rede; verificacao de atualizacao roda depois, com timeout.
- Instancia antiga travada sem janela e encerrada ao abrir de novo; se ja estiver aberto, avisa.
- Config/state corrompidos ganham backup e voltam ao padrao, sem travar a abertura.
- Download sem progresso por 60s e cancelado e tenta direto; pacote ja baixado e reaproveitado.
- Erros sao registrados em %LOCALAPPDATA%\FullDiveTech\logs\fulldivetech.log e mostrados em portugues, nunca fecha calado.

## Jogo 0.13.1 — Vila Leve — 08/12/2026
- Otimizacao de verdade: bench na RX 580 de 22,6 para 31-35 fps medios.
- Moradores animam por distancia (perto suave, longe economico), sem
  outline/sombra real nos NPCs (sombra blob barata), biblioteca de
  animacao enxuta.
- Fusao de geometria preserva sombra/visibilidade do detalhe, sombra
  mais barata, grama some de longe, qualidade Media com FXAA.

## Jogo 0.13.0 — Vila Viva — 08/12/2026
- Criacao de personagem: nome, corpo base, cabelo, roupa e acessorio num
  personagem unico (acabou trocar nos numeros 1/2/3). Refazer com P.
- 6 moradores novos na Vila Sakura com rotina diaria (praca, rua, mercado,
  igreja, rio, casa), dialogo e voz pt-BR. O dia passa com amanhecer,
  entardecer e noite de lanternas.
- Otimizacao de desempenho e qualidade Baixa/Media/Alta com efeito real.
- Glitches: lanterna com nucleo visivel, janelas laterais dos dois lados.

## Jogo 0.12.4 — Menu em Abas — 08/12/2026
- Menu ESC separado em abas: Configuracoes (Audio, Video com qualidade/resolucao/tela cheia, Jogo) e Teclas.
- Teclas reatribuiveis: clique na acao e pressione a nova tecla; conflito troca as duas, ESC continua fixo, botao restaura o padrao. Tudo salvo no PC.


## Jogo 0.12.3 — Audio e Menu — 08/12/2026
- Audio novo: efeitos reais Kenney CC0 (passos, combate, UI, moeda,
  portas), ambiente de vento/agua/passaros filtrado e normalizado, e
  voz pt-BR de verdade para Mira, Luna e Ren nos dialogos.
- Menu ESC estilo MMO, sem pausar o jogo: volumes (geral, efeitos,
  voz), sensibilidade do mouse, qualidade, tela cheia, controles,
  voltar para a praca e sair. Configuracoes ficam salvas no PC.

## Jogo 0.12.2 — Fisica Estavel — 07/12/2026
- Fisica independente de FPS: inimigos, projeteis e portas agora rodam no
  tick de fisica fixo (antes dependiam do FPS de render e o comportamento
  mudava de maquina para maquina).
- Auditoria andando deterministica (passo de fisica igual ao do jogo).
- Lareira fora da cama: layout interno reorganizado e espelhado entre casas.

## Jogo 0.12.1 — Margem do Rio — 07/12/2026
- Saída do rio andando corrigida: a rampa da margem até o terraço das
  casas era íngreme demais e travava dependendo do frame; agora é suave
  e robusta (auditoria andando 92/92 na VM e na RX 580).

## Jogo 0.12.0 — Auditoria Andando — 07/12/2026
- Playtest andando o mapa inteiro (92 trechos, ~1 km): praça, torii,
  planícies, Rei Gelatina, encostas, rua, todas as 11 casas por dentro,
  ponte, igreja por dentro, moinho e rio.
- Casas das pontas da rua reposicionadas: a porta abria para dentro da
  casa vizinha e as pegadas se sobrepunham.
- Pedra removida do caminho da igreja; caminho contorna a parede oeste.
- Margem do rio mais suave para sair da água andando; cabeceiras da
  ponte sem cova-armadilha embaixo do deck.

## Jogo 0.11.0 — Rua da Vila Sakura — 07/12/2026
- Rua de verdade na vila: paralelepípedo desenhado com calçada e meio-fio,
  ligando praça, rua da vila e ponte; praça no mesmo calçamento.
- Telhado limpo: sem tora/cumeeira de madeira atravessada, chaminé menor
  integrada, cumeeira de telha discreta.
- Cidade inicial estilo VRMMO: placa no cruzamento, bandeiras coloridas na
  rua, lampiões e barracas compondo o hub, sem poluição.
- Gameplay da 0.10 intacto: slimes, Rei Gelatina, pulo, interiores, combate.

## Jogo 0.10.1 — Faxina da Vila — 07/12/2026
- Faxina visual: zonas de exclusão ao redor de casas, igreja, moinho, praça
  e barracas — árvores, arbustos, pedras e detalhe de chão não nascem mais
  dentro nem encostados em construção.
- Centro da vila respirando: menos arbusto/grama/pétala/pedrinha empilhados
  na rua, cercas internas removidas, pedras de caminho menores e espaçadas.
- Cumeeira do telhado contida (sem tora saindo do topo das casas) e árvores
  fixas reposicionadas para fora das construções.
- Conteúdo da 0.10.0 intacto: slimes, Rei Gelatina, pulo, interiores, combate.

## Full Dive Tech 0.2.0 — 06/12/2026
- Sem janela de prompt separada: tudo acontece dentro do app.
- Download mostra só uma barra com a porcentagem crescendo, sem lista.
- Visual mais bonito: fundo preto profundo, painéis escuros e destaque coral.

## Full Dive Tech 0.1.0 — 06/12/2026
- Novo gerenciador de versões do projeto.
- Verifica canal de atualização (manifest.json HTTPS), baixa com progresso,
  confere SHA-256 e instala em pasta versionada.
- Botão JOGAR executa a versão atual.
- Importar zip local, lista de versões instaladas e rollback.
- Abas de novidades, documentação, configurações e registro.

## Jogo 0.10.0 — Planícies Vivas — 07/12/2026
- Primeiro loop de jogo de verdade: slimes vivos nas Planícies com IA
  (vagueia, percebe, persegue pulando, investida telegrafada), combate com
  dano flutuante, hitstop, knockback, barra de HP, drops de moeda/poção,
  XP/nível e moedas no HUD. Morte renasce na praça sem punição pesada.
- Mini-chefe opcional Rei Gelatina (sudoeste): pulos, investida e onda de
  choque telegrafada.
- Pulo de verdade (Ctrl ou botão direito, segurando a intenção no Espaço),
  step-up automático em objetos baixos e entrada da ponte pelo centro.
- Auditoria de colisão andando: cercas e corrimãos agora colidem; casas,
  igreja, árvores, pedras, barracas, lanternas, moinho e boneco conferidos.
- Interiores visitáveis: casas da vila e igreja com porta que abre ao
  aproximar, piso/teto, móveis (mesa, cadeiras, cama, estante, lareira,
  tapete), bancos/altar/vitrais na igreja e colisão interna.

## Jogo 0.9.2 — Ponte e Detalhes — 07/12/2026
- Ponte em arco contínuo com tábuas acompanhando a inclinação: acabou a ponte-escada.
- Câmera não entra mais na parede no vão entre as casas perto do rio.
- Arbustos com volume de verdade, sem disco achatado no gramado.
- Ilhas flutuantes escuras removidas do céu.
- Espuma do rio colada na água, sem plano flutuante na margem.

## Jogo 0.9.1 — Polimento Cidade Celeste — 07/12/2026
- Colinas com colisão de verdade e câmera que não entra no terreno nem nas casas.
- Rio vivo: água com brilho e movimento, espuma na margem, vadeio e natação.
- Casas assentadas no declive, tons quentes, igreja com vitrais coloridos.
- Casa removida da frente da ponte: travessia praça → vila → ponte → igreja livre.
- Mais grama macia, flores e detalhe nas encostas e margens.

## Jogo 0.9.0 — Expansão Cidade Celeste — 07/12/2026
- Mapa maior com relevo real, vila com 11 casas, igreja, moinho, rio e ponte.
- Grama macia em tufos, flores, pétalas, árvores e rochedos texturizados.
- Som ambiente, passos, efeitos e blips de diálogo por NPC.
- NPCs diferenciados, personalização no P, inventário no Tab e hotbar de habilidades estilizada.

## Jogo 0.8.0 — Primeiros Passos — 06/12/2026
- 3 NPCs anime na praça (Mira, Luna e Ren) com nome flutuante e conversa no E.
- Missão única de teste "Primeiros Passos": conversar com a Mira, treinar no
  boneco (0/3) e concluir com +100 XP e nível 2. Mundo continua livre.
- HUD de RPG: HP/MP e nível, hotbar de 5 slots, minimapa circular.
- Caminho de pedras até a praça, sakuras mais rosas, céu e luz mais vibrantes.

## Jogo 0.7.1 — v7.1 personagem — 06/12/2026
- Primeira pessoa corrigida: a câmera agora acompanha o osso da cabeça,
  seguindo a inclinação e o balanço do corpo ao andar e correr.
  Antes ela ficava no centro do jogador e o pescoço aparecia na frente.

## Jogo 0.7.0 — v7 personagem — 06/12/2026
- Personagem anime jogável (3 trocáveis nas teclas 1/2/3), primeira e
  terceira pessoa (V), corpo visível ao olhar para baixo.
- Intenção no Espaço: WASD dá direção, só anda segurando Espaço.
- Soco (clique/F), magia (Q), rolar (C), boneco de treino.
- Clareirão de exploração: praça, sakura, torii, caminho, lago, lanternas.
- Sem COGITO; app full-dive próprio sobre Godot 4.5.1.
- Aguardando teste no PC/RX 580 do Vinicios.
