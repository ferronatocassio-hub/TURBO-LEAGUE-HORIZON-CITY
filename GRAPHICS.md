# Plano gráfico de alta qualidade

O renderer Compatibility foi escolhido como ponto de partida para maior cobertura de dispositivos Android e desktop. Isso **não** significa gráficos automaticamente fotorrealistas.

## PC
- Avaliar renderer Forward+ em uma variante de PC.
- Usar materiais PBR, reflection probes e screen-space effects onde forem adequados.
- Sombras direcionais de alta resolução e ambient occlusion, medindo o custo.
- Água com shader dedicado, fresnel, normal maps animados e reflexos controlados.
- Texturas 2K/4K apenas onde justificadas e com mipmaps/streaming.

## Android
- Criar preset separado com resolução dinâmica e limite de efeitos.
- Reduzir sombras, transparências, pós-processamento e distância de desenho quando necessário.
- Medir FPS, memória, temperatura e consumo em aparelho real.
- Preferir LODs, meshes otimizadas e instancing para vegetação.

## Atenção
Água “cristalina”, reflexos e sombras realistas precisam de shader, geometria e assets próprios. A versão incluída apenas demonstra materiais básicos e luz com sombra.
