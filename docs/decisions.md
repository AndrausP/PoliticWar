# Decisões técnicas

## Sessão 2026-11-04 — seleção cinematográfica de países

| Data | Decisão/Erro | Motivo | Agente |
|---|---|---|---|
| 2026-11-04 | Criar `src/shared/NationProfiles.luau` e aplicar seus traits em `Civ.recalcMods`. | Uma fonte compartilhada evita divergência entre a promessa da interface e o efeito de jogo. | Architect |
| 2026-11-04 | Preservar `GameServer.chooseNation` e os remotes existentes. | O servidor já valida existência, vida, território, disponibilidade e troca, e continua compatível com aproximadamente 179 nações. | Tech Lead — Heitor |
| 2026-11-04 | Filtrar somente a apresentação inicial para seis países. | O novo onboarding não deve reduzir a capacidade do domínio nem duplicar regras de disponibilidade. | Product Owner — Jhalim Habey |
| 2026-11-04 | Implementar líderes em 2D procedural e seis entradas tecnológicas canceláveis. | Atende ao estilo Roblox dentro da arquitetura atual sem introduzir rigs e assets externos. | Designer — Aurora |
| 2026-11-04 | Usar sons oficiais Roblox configuráveis para hover, seleção e confirmação. | O feedback precisa ser audível por padrão sem depender de uploads privados. | Product Owner — Jhalim Habey |
| 2026-11-04 | Considerar `State.me` como confirmação de sucesso e `Notify` de erro como retorno à seleção. | Esses são os contratos disponíveis sem adicionar remote novo ao servidor. | Architect |
