# Graph Report - PoliticWar  (2026-11-04)

## Corpus Check
- 32 files · ~54,575 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 254 nodes · 326 edges · 30 communities (19 shown, 11 thin omitted)
- Extraction: 95% EXTRACTED · 5% INFERRED · 0% AMBIGUOUS · INFERRED: 17 edges (avg confidence: 0.82)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f0359c4a`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Estabilidade e validação antes da expansão
- GameServer.server.luau
- Domínio Mundial (PoliticWar)
- MapView.luau
- Panels.luau
- NationMenu.luau
- Client.client.luau
- DetailView.luau
- make_pdf.py
- make_worldmap.py
- Icons.luau
- run_render_test.sh
- run_tests.sh
- 001 — Seleção cinematográfica de países
- NationEntrance.luau
- NationProfiles.luau
- Decisões técnicas
- business-rules.md
- errors-aprendidos.md
- patterns.md
- run_nation_profiles_test.sh

## God Nodes (most connected - your core abstractions)
1. `new()` - 12 edges
2. `001 — Seleção cinematográfica de países` - 11 edges
3. `window()` - 10 edges
4. `corner()` - 9 edges
5. `NationMenu.new()` - 8 edges
6. `marketPanel()` - 8 edges
7. `Domínio Mundial (PoliticWar)` - 8 edges
8. `label()` - 7 edges
9. `button()` - 7 edges
10. `armiesPanel()` - 7 edges

## Surprising Connections (you probably didn't know these)
- `Testes automatizados de interface e carga` --semantically_similar_to--> `Testes headless da simulação e renderização`  [INFERRED] [semantically similar]
  docs/Melhorias_Propostas.pdf → README.md
- `Prontidão para publicação e retenção` --rationale_for--> `Domínio Mundial (PoliticWar)`  [EXTRACTED]
  docs/Melhorias_Propostas.pdf → README.md
- `Revolução jogável como guerra civil` --conceptually_related_to--> `Leis votadas pelo parlamento`  [INFERRED]
  docs/Melhorias_Propostas.pdf → README.md
- `IA escalonada em vários ticks` --rationale_for--> `Simulação pura (Sim)`  [INFERRED]
  docs/Melhorias_Propostas.pdf → README.md
- `Sincronização de rede por deltas` --conceptually_related_to--> `GameServer`  [INFERRED]
  docs/Melhorias_Propostas.pdf → README.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Núcleo de simulação estratégica** — readme_mapa_mundi_real, readme_guerra_por_frentes, readme_economia_e_mercado_mundial, readme_leis_e_parlamento, readme_diplomacia_e_rotas_comerciais, readme_arvores_de_pesquisa_ideologicas [EXTRACTED 1.00]
- **Fluxo de estabilização e validação** — docs_melhorias_propostas_teste_multijogador_no_studio, docs_melhorias_propostas_painel_de_depuracao, docs_melhorias_propostas_registro_de_erros, docs_melhorias_propostas_sincronizacao_delta [EXTRACTED 1.00]
- **Estratégia de retenção e progressão** — docs_melhorias_propostas_perfil_persistente, docs_melhorias_propostas_temporadas_e_ranking, docs_melhorias_propostas_tutorial_guiado, docs_melhorias_propostas_monetizacao_sem_pagar_para_vencer [INFERRED 0.85]

## Communities (30 total, 11 thin omitted)

### Community 1 - "Estabilidade e validação antes da expansão"
Cohesion: 0.11
Nodes (19): Acessibilidade e modo celular, IA escalonada em vários ticks, Estabilidade e validação antes da expansão, Monetização sem pagar para vencer, Painel de depuração do dono, Perfil persistente em DataStore, Prontidão para publicação e retenção, Registro de erros para o dono (+11 more)

### Community 2 - "GameServer.server.luau"
Cohesion: 0.16
Nodes (16): broadcast(), chooseNation(), civState(), corners(), flushDelta(), fullBuffer(), nationsMeta(), newRound() (+8 more)

### Community 3 - "Domínio Mundial (PoliticWar)"
Cohesion: 0.13
Nodes (16): Blocos de aliança com vitória compartilhada, Contratos de fornecimento entre países, Equilíbrio assimétrico entre países grandes e pequenos, Revolução jogável como guerra civil, Suprimento militar dependente de cidades e ferrovias, Árvores de pesquisa ideológicas, Diplomacia e rotas de comércio, Domínio Mundial (PoliticWar) (+8 more)

### Community 4 - "MapView.luau"
Cohesion: 0.15
Nodes (4): clamp255(), MapView:buildRow(), MapView:drawTile(), pack()

### Community 5 - "Panels.luau"
Cohesion: 0.52
Nodes (13): armiesPanel(), bar(), button(), corner(), diplomacyPanel(), label(), marketPanel(), new() (+5 more)

### Community 6 - "NationMenu.luau"
Cohesion: 0.13
Nodes (17): color(), FlagRenderer.render(), frame(), asColor(), corner(), label(), makeRow(), NationMenu:canSelect() (+9 more)

### Community 7 - "Client.client.luau"
Cohesion: 0.23
Nodes (7): charCard(), updateCharacters(), box(), pick(), Portraits.make(), Portraits.makeLeader(), profileColor()

### Community 8 - "DetailView.luau"
Cohesion: 0.32
Nodes (3): c255(), DetailView:drawTile(), pack()

### Community 19 - "001 — Seleção cinematográfica de países"
Cohesion: 0.10
Nodes (19): 001 — Seleção cinematográfica de países, 1. Dados e efeitos nacionais, 2. Fluxo e apresentação, 3. Responsividade e validação, Arquivos previstos, Catálogo compartilhado, Configuração e áudio, Contratos finais (+11 more)

### Community 21 - "NationEntrance.luau"
Cohesion: 0.36
Nodes (5): frame(), NationEntrance.new(), NationEntrance:play(), scanLine(), toColor()

## Knowledge Gaps
- **39 isolated node(s):** `run_nation_profiles_test.sh script`, `run_render_test.sh script`, `run_tests.sh script`, `Sessão 2026-11-04 — seleção cinematográfica de países`, `Regras de negócio` (+34 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Sim.new()` connect `GameServer.server.luau` to `Sim.luau`?**
  _High betweenness centrality (0.021) - this node is a cross-community bridge._
- **Why does `NationMenu:refreshSelection()` connect `NationMenu.luau` to `Client.client.luau`?**
  _High betweenness centrality (0.020) - this node is a cross-community bridge._
- **What connects `run_nation_profiles_test.sh script`, `run_render_test.sh script`, `run_tests.sh script` to the rest of the system?**
  _39 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Sim.luau` be split into smaller, more focused modules?**
  _Cohesion score 0.05405405405405406 - nodes in this community are weakly interconnected._
- **Should `Estabilidade e validação antes da expansão` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Should `Domínio Mundial (PoliticWar)` be split into smaller, more focused modules?**
  _Cohesion score 0.13333333333333333 - nodes in this community are weakly interconnected._
- **Should `NationMenu.luau` be split into smaller, more focused modules?**
  _Cohesion score 0.12807881773399016 - nodes in this community are weakly interconnected._