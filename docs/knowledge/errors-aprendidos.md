# Erros aprendidos

| Data | Decisão/Erro | Motivo | Agente |
|---|---|---|---|
| 2026-11-04 | A primeira implementação reiniciava retrato e animação em cada pacote de `State`. | `update()` chamava `refreshSelection()` sem distinguir mudança de seleção de atualização de disponibilidade. A correção guarda `renderedSelection` e só reanima quando o país muda. | QA — Jubileu |
| 2026-11-04 | O modal inicialmente herdava o `UIScale` global do HUD e encolhia para 55% em mobile. | O overlay estava no mesmo `ScreenGui` escalado. A correção criou `NationSelection`, um `ScreenGui` dedicado sem essa escala. | QA — Jubileu |
| 2026-11-04 | O teste headless do catálogo não foi executado. | O checkout não possui runtime Luau configurado e o runner legado usa caminho absoluto externo. Executar após configurar `LUAU` ou adicionar toolchain local. | Dev Backend — Edmundo |
| 2026-11-04 | Erros recebidos por `Notify` não têm correlação com a solicitação `choose`. | O contrato atual usa um canal genérico de notificação. Validar concorrência no Studio e considerar request ID em evolução futura. | QA — Jubileu |
