# 001 — Seleção cinematográfica de países

Status: Concluído com validação manual pendente  
Sprint: Sem sprint, execução imediata solicitada pelo usuário  
Estimativa: 3 dias  
Veredito: ✅ implementado e aprovado pelo QA

## Motivo do veredito

A base atual já possui seleção, disponibilidade e confirmação autoritativa no servidor. A interface e os perfis nacionais podem ser construídos sobre esses contratos. O risco está na validação visual e sonora dentro do Roblox Studio, porque o repositório não contém modelos, sons nem testes automatizados de UI.

## Escopo

Implementar o fluxo `Menu principal → Buscar partida → Selecionar país e líder → Confirmar → Entrar`, preservando `GameServer.chooseNation` como autoridade.

A experiência inicial contém somente:

- Brasil
- Estados Unidos
- China
- Rússia
- Alemanha
- Japão

Cada país terá bandeira, líder fictício em estilo Roblox, cargo, estilo de governo, bônus nacional, penalidade nacional, paleta e animação própria. A tela não terá habilidades.

## Decisões técnicas

- Manter a arquitetura de interface 2D existente. O líder será procedural, com aparência de personagem Roblox, sem exigir rigs ou assets 3D externos.
- Criar um catálogo compartilhado dos seis perfis, indexado pelos nomes exatos de `WorldMap`.
- Bônus e penalidades terão efeito real na simulação. A mesma fonte compartilhada alimentará a interface e os modificadores de `Civ`, evitando texto promocional sem efeito de jogo.
- Filtrar apenas a experiência visual para os seis países. O servidor continuará validando toda escolha e não receberá duplicação da regra de disponibilidade.
- Modelar `NationMenu` como estados `menu`, `searching`, `selecting` e `confirming`.
- Usar token de animação ou versão de seleção para cancelar tweens e efeitos anteriores quando o jogador trocar rapidamente de país.
- Inferir sucesso pelo `State.me`, conforme o contrato atual. Notificações de erro devolvem a interface ao estado selecionável.
- Centralizar IDs de áudio em configuração, com defaults oficiais da Roblox Creator Store e suporte a override.
- Manter `GameServer.server.luau` inalterado. O servidor continua aceitando aproximadamente 179 nações e `chooseNation` permanece como única autoridade da escolha.
- Manter os traits nacionais após mudança de regime. Governo e traits são dimensões distintas do estado da civilização.

## Contratos finais

### Catálogo compartilhado

`src/shared/NationProfiles.luau` expõe:

- `ORDER` — nomes exatos dos seis países na ordem da interface.
- `BY_NAME` — perfil indexado pelo nome exato de `WorldMap`.
- `get(name)` — retorna perfil ou `nil`.
- `isFeatured(name)` — informa se a nação pertence ao fluxo inicial.
- `list()` — retorna os seis perfis na ordem declarada.
- `effects(name)` — retorna modifiers nacionais normalizados.
- `validate(worldNames)` — valida cobertura, unicidade, governo e formato dos efeitos.

Cada perfil contém governo inicial com chave e rótulo, líder fictício, cargo, bônus, penalidade, efeitos reais, paleta, bandeira e tipo de entrada.

### Domínio

`Civ.luau` usa o governo inicial do perfil quando houver catálogo e preserva o fallback atual para as demais nações. `recalcMods` soma os efeitos nacionais aos modifiers já derivados de governo, leis e habilidades. Mudança de governo não remove traits nacionais.

### Interface

`NationMenu.new(parent, fmt, onConfirm, onFocus, options?)` preserva o construtor atual e recebe opções adicionais sem quebrar chamadas existentes.

Estados válidos: `menu → searching → selecting → confirming`.

APIs públicas adicionais:

- `setFlowState(state)`
- `setConfirming(countryId)`
- `resolveConfirm(success, message?)`
- `isConfirming()`
- `destroy()`

`NationEntrance.luau` controla tweens por versão de seleção, cancela a entrada anterior e implementa seis tipos. `FlagRenderer.luau` desenha bandeiras procedurais. `Portraits.makeLeader` produz o líder 2D em estilo Roblox.

No mobile, a seleção usa modal de tela inteira com lista e palco. No desktop, preserva lista lateral e palco de detalhes.

### Integração cliente-servidor

`Client.client.luau` mantém `Action:FireServer("choose", id, 0)`. `State.me` confirma sucesso e `Notify` resolve erro. Durante `confirming`, novos envios ficam bloqueados. Cliques no mapa fora do catálogo não mudam a seleção enquanto o fluxo inicial estiver ativo.

### Configuração e áudio

`Config.luau` define duração da busca, volume e IDs configuráveis. Defaults aprovados:

- Hover: `rbxassetid://12221990` — `electronicpingshort.wav`, autor Roblox.
- Seleção: `rbxassetid://12222200` — `swoosh.wav`, autor Roblox.
- Confirmação: `rbxassetid://12221944` — `bass.wav`, autor Roblox.

O cliente aceita override desses IDs sem alterar `NationMenu`.

## Arquivos previstos

- `src/shared/NationProfiles.luau` — catálogo, traits, governo, líder, bandeira, paleta e perfil de animação.
- `src/shared/Civ.luau` — aplicação dos modificadores nacionais reais.
- `src/client/NationMenu.luau` — fluxo completo, layout, busca, lista, detalhes, estados e áudio.
- `src/client/NationEntrance.luau` — animações canceláveis e seis perfis de entrada.
- `src/client/FlagRenderer.luau` — bandeiras procedurais.
- `src/client/Portraits.luau` — `makeLeader` para composição procedural do líder estilo Roblox.
- `src/client/Client.client.luau` — integração dos estados, confirmação e retorno do servidor.
- `src/shared/Config.luau` — tempos e IDs de áudio configuráveis, se necessário.
- `tools/nation_profiles_test.luau` e script de execução — cobertura do catálogo e dos modifiers de `Civ`.

## Sequência de execução

### 1. Dados e efeitos nacionais

O que fazer: criar `NationProfiles` com os seis países, contratos de consulta/validação, líder, cargo, governo, bônus, penalidade, efeitos, cores, bandeira e entrada. Integrar governo inicial e modifiers em `Civ` sem alterar `GameServer`.

Critério de conclusão: catálogo válido e único, seis países cobertos, bônus e penalidades aplicados pela simulação e descritos com os mesmos valores na interface.

Depende de: Nenhuma.

### 2. Fluxo e apresentação

O que fazer: implementar a máquina de estados compatível em `NationMenu`, busca visual, seleção filtrada, bandeiras, `makeLeader`, governo, traits, confirmação e erro. Criar `NationEntrance` com seis variações na linguagem cinza tecnológica comum e cancelamento versionado.

Critério de conclusão: o jogador percorre os quatro estados, alterna rapidamente entre países sem sobreposição, só confirma país livre e recebe feedback visual e sonoro em hover, seleção e confirmação.

Depende de: Dados e efeitos nacionais.

### 3. Responsividade e validação

O que fazer: integrar ack por `State.me`, erro por `Notify`, modal mobile, layout desktop, testes do catálogo/Civ, testes headless existentes e revisão manual no Studio.

Critério de conclusão: lista, líder, traits e confirmação permanecem legíveis e acionáveis em viewport móvel; escolha indisponível não fecha o menu; confirmação duplicada é bloqueada; mapa, HUD, personagens e painéis continuam carregando.

Depende de: Fluxo e apresentação.

## Critérios de aceite

- [x] Botão Jogar é a ação primária do menu.
- [x] Busca de partida apresenta progresso visual e transita para seleção.
- [x] Somente os seis países aprovados aparecem na lista inicial.
- [x] Cada item mostra bandeira, nome e disponibilidade.
- [x] Cada seleção mostra líder fictício, cargo, governo, bônus e penalidade.
- [x] Nenhuma habilidade aparece nessa tela.
- [x] Cada país possui entrada visual distinta e reconhecível no código.
- [x] Troca rápida cancela a animação anterior por versão e limpeza de efeitos.
- [x] Hover, seleção e confirmação usam os três sons oficiais configurados, com volumes próprios e possibilidade de override.
- [x] Confirmação fica bloqueada sem seleção, durante envio e para país ocupado.
- [x] Sucesso continua passando por `Action:FireServer("choose", id, 0)` e `State.me`.
- [x] Erro do servidor mantém a interface aberta e permite nova escolha.
- [x] Bônus e penalidades apresentados alteram de fato os modifiers da civilização.
- [x] O modal usa `ScreenGui` próprio e breakpoint baseado na viewport para desktop e mobile.
- [ ] Testes automatizados existentes e teste do catálogo passam.
- [ ] Fluxo é validado no Roblox Studio sem novos erros.

## Resultado da validação

- QA aprovado após corrigir dois bloqueios: a animação não reinicia em pacotes periódicos de `State`, e o modal não herda o `UIScale` do HUD.
- `rojo build default.project.json` passou e gerou o place de validação.
- `git diff --check` passou, restando apenas aviso de normalização de fim de linha em `NationMenu.luau`.
- O teste headless do catálogo foi criado, mas não executado por falta de runtime Luau configurado no checkout.
- Permanecem pendentes no Roblox Studio a validação visual do mobile, a reprodução/mixagem dos três sons e a concorrência real pela mesma nação.
- `Notify` não possui correlação com a solicitação de escolha; um erro não relacionado durante `confirming` pode liberar nova tentativa.

## Riscos e mitigação

- Assets de áudio podem sofrer restrição de reprodução na experiência. Mitigação: defaults oficiais da Roblox, IDs centralizados, override configurável e validação no Studio.
- Parser externo reporta sintaxe parcial em Luau. Mitigação: usar Luau/Rojo reais como fonte de validação.
- Scripts apontam para executável Luau externo. Mitigação: localizar binário disponível antes de registrar falha de teste.
- A interface filtra seis países enquanto o domínio contém 179. Mitigação: catálogo compartilhado e servidor mantido como autoridade.
- Animações podem acumular ao trocar de seleção. Mitigação: cancelamento por token e limpeza explícita de efeitos.

## Fora do escopo

- Matchmaking real entre servidores.
- Modelos 3D importados, rigs R6/R15 e animações de esqueleto.
- Alterações no sistema geral de habilidades do HUD.
- Expansão dos perfis para os demais países do mapa.
