# Full Dive Tech

Central do projeto Full Dive: versões do jogo, atualizações, documentação,
changelog e rollback num lugar só.

## Como usar

1. Dê dois cliques em **FullDiveTech.bat**.
2. Se o canal de atualização estiver configurado, o app verifica sozinho ao
   abrir e, com "atualização automática" ligada, baixa e instala a versão nova.
3. Clique em **JOGAR** para executar a versão atual.
4. Sem canal configurado, use **Importar zip local** e escolha o pacote da
   versão (ex.: o zip da v7) informando o número da versão.

As versões ficam em `%LOCALAPPDATA%\FullDiveTech\versions\<versão>`, cada uma
na sua pasta. Atualizar nunca apaga a anterior: dá para voltar em
**Versões instaladas → Voltar para anterior**.

## Como o Muse opera o app remotamente

O Muse não entra no seu PC. O que ele opera é o **canal de atualização**:
publica um `manifest.json` + o pacote `.zip` do jogo num endereço HTTPS que
os dois acessam. Ao abrir, o Full Dive Tech lê o manifest, compara a versão,
baixa o pacote, confere o SHA-256 e instala. Para você, é só abrir e jogar.

Segurança: o manifest não executa comandos no seu PC. Ele só pode apontar
para um `.zip` HTTPS cujo SHA-256 precisa bater, e o app só executa o `.exe`
do jogo dentro da pasta da versão instalada.

## Estado atual

- Gerenciador: v0.2.0 (este pacote).
- Jogo mais recente conhecido: **v7 personagem (0.7.0)**.
- Canal remoto: ainda não conectado — falta escolher/conectar onde o Muse
  publica (ex.: GitHub Releases). Até lá, importar zip local funciona.
