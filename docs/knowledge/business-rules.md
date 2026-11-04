# Regras de negócio

| Data | Decisão/Erro | Motivo | Agente |
|---|---|---|---|
| 2026-11-04 | O jogador percorre `Jogar → busca visual → seleção → confirmação` e só entra após o servidor confirmar país e líder. | A entrada precisa comunicar identidade estratégica e impedir envio sem escolha válida. | Product Owner — Jhalim Habey |
| 2026-11-04 | A seleção inicial exibe Brasil, Estados Unidos, China, Rússia, Alemanha e Japão, com bandeira, líder fictício Roblox, cargo, governo, bônus e penalidade, sem habilidades. | O usuário aprovou um elenco inicial de seis países e restringiu esta tela a traits nacionais. | Product Owner — Jhalim Habey |
| 2026-11-04 | Bônus e penalidades nacionais alteram a simulação e persistem após mudança de regime. | Exibir traits sem efeito real criaria uma promessa falsa ao jogador. | Product Owner — Jhalim Habey |
| 2026-11-04 | País ocupado não pode ser confirmado, confirmação duplicada fica bloqueada e erro mantém a seleção aberta. | A autoridade de disponibilidade permanece no servidor e o jogador precisa recuperar a escolha sem perder o fluxo. | Product Owner — Jhalim Habey |
