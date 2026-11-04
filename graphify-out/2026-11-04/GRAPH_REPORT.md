# Graph Report - .  (2026-11-04)

## Corpus Check
- Corpus is ~47,087 words - fits in a single context window. You may not need a graph.

## Summary
- 188 nodes · 243 edges · 21 communities (15 shown, 6 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.82)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- Simulação Militar
- Roadmap e Qualidade
- Servidor da Partida
- Regras de Estratégia
- Renderização do Mapa
- Painéis da Interface
- Seleção de Nações
- Cliente e Personagens
- Visão Detalhada
- Gerador do PDF
- Gerador do Mapa
- Ícones da Interface
- Script de Renderização
- Script de Testes

## God Nodes (most connected - your core abstractions)
1. `new()` - 12 edges
2. `window()` - 10 edges
3. `corner()` - 9 edges
4. `label()` - 9 edges
5. `marketPanel()` - 8 edges
6. `Domínio Mundial (PoliticWar)` - 8 edges
7. `button()` - 7 edges
8. `armiesPanel()` - 7 edges
9. `skillsPanel()` - 7 edges
10. `politicsPanel()` - 7 edges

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

## Communities (21 total, 6 thin omitted)

### Community 1 - "Roadmap e Qualidade"
Cohesion: 0.11
Nodes (19): Acessibilidade e modo celular, IA escalonada em vários ticks, Estabilidade e validação antes da expansão, Monetização sem pagar para vencer, Painel de depuração do dono, Perfil persistente em DataStore, Prontidão para publicação e retenção, Registro de erros para o dono (+11 more)

### Community 2 - "Servidor da Partida"
Cohesion: 0.18
Nodes (14): broadcast(), chooseNation(), civState(), corners(), flushDelta(), fullBuffer(), nationsMeta(), newRound() (+6 more)

### Community 3 - "Regras de Estratégia"
Cohesion: 0.13
Nodes (16): Blocos de aliança com vitória compartilhada, Contratos de fornecimento entre países, Equilíbrio assimétrico entre países grandes e pequenos, Revolução jogável como guerra civil, Suprimento militar dependente de cidades e ferrovias, Árvores de pesquisa ideológicas, Diplomacia e rotas de comércio, Domínio Mundial (PoliticWar) (+8 more)

### Community 4 - "Renderização do Mapa"
Cohesion: 0.15
Nodes (4): clamp255(), MapView:buildRow(), MapView:drawTile(), pack()

### Community 5 - "Painéis da Interface"
Cohesion: 0.52
Nodes (13): armiesPanel(), bar(), button(), corner(), diplomacyPanel(), label(), marketPanel(), new() (+5 more)

### Community 6 - "Seleção de Nações"
Cohesion: 0.29
Nodes (6): corner(), makeRow(), NationMenu.new(), NationMenu:refresh(), new(), norm()

### Community 7 - "Cliente e Personagens"
Cohesion: 0.24
Nodes (6): charCard(), updateArmyCard(), updateCharacters(), box(), pick(), Portraits.make()

### Community 8 - "Visão Detalhada"
Cohesion: 0.32
Nodes (3): c255(), DetailView:drawTile(), pack()

## Knowledge Gaps
- **18 isolated node(s):** `run_render_test.sh script`, `run_tests.sh script`, `Roblox`, `Rojo + Luau Toolchain`, `Natural Earth` (+13 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **6 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Sim.new()` connect `Simulação Militar` to `Servidor da Partida`?**
  _High betweenness centrality (0.039) - this node is a cross-community bridge._
- **Why does `newRound()` connect `Servidor da Partida` to `Simulação Militar`?**
  _High betweenness centrality (0.038) - this node is a cross-community bridge._
- **Why does `Domínio Mundial (PoliticWar)` connect `Regras de Estratégia` to `Roadmap e Qualidade`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `label()` (e.g. with `charCard()` and `updateArmyCard()`) actually correct?**
  _`label()` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `run_render_test.sh script`, `run_tests.sh script`, `Roblox` to the rest of the system?**
  _18 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Simulação Militar` be split into smaller, more focused modules?**
  _Cohesion score 0.05263157894736842 - nodes in this community are weakly interconnected._
- **Should `Roadmap e Qualidade` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._