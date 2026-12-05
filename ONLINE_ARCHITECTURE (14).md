# Arquitetura online proposta (não implementada)

Para um jogo competitivo de futebol de carros, não confiar no cliente para determinar gols, placar ou resultado final.

## Componentes sugeridos
- Cliente Godot: input, renderização, predição local e interpolação.
- Serviço de autenticação e perfil.
- Serviço de lobby/matchmaking.
- Servidor dedicado autoritativo: posições válidas, colisões principais, bola e placar.
- Serviço de progressão/inventário com validação server-side.
- Telemetria opcional e consentida.

## Requisitos antes de lançar
- Protocolo de rede versionado.
- Reconexão e tratamento de desconexão.
- Limite de taxa, validação de inputs e proteção contra replay.
- Testes de latência e perda de pacotes.
- Privacidade, retenção mínima de dados e segurança de contas.

Não há backend, servidor ou multiplayer funcional dentro deste ZIP.
