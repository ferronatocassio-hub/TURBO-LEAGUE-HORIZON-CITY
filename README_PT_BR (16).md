# TURBO LEAGUE: HORIZON — Projeto-base Godot

**Tipo:** protótipo jogável inicial / código-fonte editável  
**Plataformas-alvo:** Android e Windows/Linux PC  
**Engine:** Godot 4.x (não usa Unreal Engine)  
**Estado:** scaffold de protótipo; não é um jogo comercial completo nem um APK compilado.

## O que existe neste pacote

- Cena 3D criada em tempo de execução, com arena e cenário brasileiro estilizado.
- Carro arcade controlado por teclado.
- Bola física, gols e placar local.
- Cronômetro e reinício de partida.
- Painel de oficina com controles de potência, aderência e turbo.
- Materiais metálicos, iluminação direcional com sombra e água azul translúcida.
- Estrutura inicial e documentação de próximos passos.

## Como abrir

1. Instale o Godot 4.x pelo site oficial: https://godotengine.org/download
2. Extraia o ZIP.
3. Abra o Godot Project Manager e escolha **Importar**.
4. Selecione `project.godot` dentro da pasta extraída.
5. Abra o projeto e pressione **F6** (cena atual) ou **F5** (projeto).
6. Controles de PC: W/Seta para cima acelera; S/Seta para baixo freia; A/D ou setas viram; Espaço turbo; E salto; R reposiciona o carro.

## Android

O projeto ainda não contém APK assinado. Para exportar:
1. Instale os templates de exportação da mesma versão do Godot.
2. Configure Android SDK/JDK no Editor Settings.
3. Configure o preset Android ARM64 e teste em aparelho real.
4. Ajuste escala e posição dos controles táteis, desempenho e resolução.
5. Gere APK/AAB depois de corrigir e testar todos os avisos/erros.

## Limitações honestas desta versão

- O mundo usa meshes primitivas de placeholder; não há modelos de carro de alta qualidade, cidades detalhadas, malhas de terreno realistas ou assets PBR profissionais.
- A água é um material translúcido simples; não implementa simulação física, refração avançada ou ondas realistas.
- Sombras e reflexos dependem do renderer, da GPU e das configurações. Reflexos de qualidade alta exigem probes/SSR e testes por dispositivo.
- A condução é arcade e não uma simulação de veículo de nível Forza.
- A interface de toque é visual e ainda precisa ser ligada ao controlador de veículo e testada em multi-toque.
- A oficina aplica multiplicadores básicos, não um sistema completo de peças, preços, inventário ou salvamento.
- Multiplayer online **não está implementado**. Esta versão só roda local/offline.
- Não há lobby, matchmaking, servidor dedicado, anticheat, contas, compras ou salvamento em nuvem.
- Código não foi compilado nem executado no Godot neste ambiente; é necessário abrir no Godot e corrigir qualquer incompatibilidade antes de considerar funcional.

## Próximas etapas recomendadas

1. Abrir e validar o projeto no Godot 4.x.
2. Conectar controles táteis com sinais `button_down`/`button_up` ao controlador.
3. Trocar primitivas por modelos otimizados e materiais PBR licenciados.
4. Adicionar terreno modular, LOD, vegetação instanciada e áreas brasileiras.
5. Melhorar física de carro, suspensão, drift, colisões e bola.
6. Construir menu principal, garagem, peças, moedas e progressão persistente.
7. Implementar multiplayer com servidor autoritativo, replicação e reconexão.
8. Perfil de desempenho em aparelhos Android de diferentes faixas.
