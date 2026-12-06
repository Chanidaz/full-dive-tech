# Arquitetura — Full Dive Tech

## Peças

1. **Gerenciador (PC do Vinicios)** — `FullDiveTech.bat` +
   `app/FullDiveTech.ps1` (PowerShell/WinForms, sem instalação).
   Instala versões em `%LOCALAPPDATA%\FullDiveTech\versions\<versão>`,
   guarda estado em `state.json` e executa o jogo.
2. **Canal de atualização (operado pelo Muse)** — um `manifest.json` e os
   pacotes `.zip` publicados num endereço HTTPS acessível aos dois.
   Formato em `channel/manifest.example.json`.
3. **Ferramenta de publicação (lado do Muse)** — `tools/publish_release.py`:
   monta o pacote enxuto do jogo, calcula SHA-256/tamanho e gera o
   `manifest.json` pronto para publicar no canal.

## Fluxo de uma atualização

Muse constrói e testa a versão → publica pacote + manifest no canal →
Vinicios abre o Full Dive Tech → app detecta versão nova, baixa, confere
SHA-256, instala ao lado da anterior → botão JOGAR roda a nova.
Rollback continua disponível na aba de versões.

## Regras de segurança

- Canal e download somente via HTTPS.
- SHA-256 obrigatório para download remoto; sem bater, não instala.
- Manifest não contém comandos; nada remoto é executado além do `.exe`
  do jogo dentro da pasta da versão.
- Extração do zip com proteção contra caminhos fora da pasta destino.
- Publicar no canal é parte prática: contas, repositórios e uploads grandes
  precisam da confirmação do Vinicios.

## Pacotes grandes

A integração do GitHub disponível ao Muse publica arquivos de texto
(gerenciador, docs, manifest), mas não binários grandes. Então o canal fica
em duas partes: repositório GitHub público com o `manifest.json`, e o pacote
`.zip` do jogo num link HTTPS que o manifest aponta — armazenamento
temporário do Muse (expira em até 48h; o Muse republica se expirar) ou
Google Drive com link de leitura. O gerenciador não se importa com a origem:
só exige HTTPS + SHA-256 batendo.

## Próximos passos

- Criar o repositório `full-dive-tech` e selecioná-lo no app Muse para
  publicar o manifest e ligar a atualização automática.
- Auto-atualização do próprio gerenciador.
- Notas de versão e documentação vindas do canal a cada release.
- Depois: telemetria local de teste (FPS, versão, feedback) exportável
  para o Vinicios mandar ao Muse.
