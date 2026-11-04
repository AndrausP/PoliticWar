# Padrões confirmados

| Data | Decisão/Erro | Motivo | Agente |
|---|---|---|---|
| 2026-11-04 | Usar `NationProfiles` como fonte única dos seis perfis para UI e simulação. | Mantém nomes, governo, textos e modifiers consistentes e preserva o fallback das demais nações. | Architect |
| 2026-11-04 | Compor líderes, bandeiras e efeitos com Frames 2D procedurais em proporções Roblox. | O projeto já usa UI procedural e não possui rigs, modelos 3D ou pipeline de assets. | Designer — Aurora |
| 2026-11-04 | Manter o modal em `ScreenGui` próprio, fora do `UIScale` do HUD. | Um modal de viewport inteira precisa cobrir a tela e calcular o breakpoint mobile com dimensões reais. | QA — Jubileu |
| 2026-11-04 | Separar atualização de disponibilidade da renderização do país selecionado por `renderedSelection`. | Pacotes periódicos de `State` devem atualizar ocupação sem recriar o retrato ou reiniciar a animação. | QA — Jubileu |
| 2026-11-04 | Cancelar tweens e efeitos por versão antes de iniciar outra entrada. | Trocas rápidas de país não podem sobrepor líderes, scanlines ou partículas. | Architect |
