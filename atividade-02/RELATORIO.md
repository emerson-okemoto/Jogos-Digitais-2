# Relatório da Atividade 02

**Projeto:** Godot - sequência Game, Forest, Tropics e Winter  
**Disciplina:** Jogos Digitais II

## Introdução

O projeto foi desenvolvido como uma sequência de quatro cenas jogáveis conectadas. A ordem principal configurada é Game, Forest, Tropics e Winter. 

## 1. As fases

### Game (Grassland)

Tema: campo gramado com identidade visual de Grassland. O jogador começa a sequência, percorre o cenário por plataformas e segue até a casa que marca o fim da fase. A decisão de desenho foi usar esta cena como introdução simples, sem parallax, para apresentar a movimentação e encaminhar o jogador para Forest.

### Forest (Autumn Forest)

Tema: floresta de outono, com árvores e fundo em várias profundidades. O jogador percorre o terreno, salta por plataformas e avança até o ponto de transição para Tropics. A principal decisão de desenho foi utilizar seis camadas de parallax com velocidades progressivas, criando uma sensação de profundidade mais forte do que na fase inicial.

### Tropics

Tema: ambiente tropical com água, nuvens e planos de fundo em profundidades diferentes. O jogador atravessa o cenário e segue para Winter. A decisão de desenho foi reduzir o movimento vertical das camadas em relação ao horizontal, evitando que o fundo pareça subir ou descer rápido demais quando a câmera acompanha o personagem.

### Winter

Tema: cenário de inverno, com montanhas, neve e partículas. O jogador percorre a fase até os pontos de saída disponíveis. A decisão de desenho foi manter três camadas de parallax com movimento vertical mais suave e adicionar partículas de neve para reforçar a identidade do cenário.

## 2. Parallax

Os valores foram organizados do fundo mais distante para os elementos mais próximos. A lógica adotada é que as camadas distantes se movimentem menos e as camadas próximas acompanhem mais a câmera, criando a percepção de profundidade.

### Game (Grassland)

| Camada | Scale X | Scale Y |
|---|---:|---:|
| ParallaxLayer-5 | 0.1 | 0.1 |
| ParallaxLayer-4 | 0.2 | 0.2 |
| ParallaxLayer-3 | 0.3 | 0.3 |
| ParallaxLayer-2 | 0.4 | 0.4 |
| ParallaxLayer-1 | 0.5 | 0.5 |

### Forest (Autumn Forest)

| Camada | Scale X | Scale Y |
|---|---:|---:|
| ParallaxLayer-6 | 0.1 | 0.1 |
| ParallaxLayer-5 | 0.2 | 0.2 |
| ParallaxLayer-4 | 0.3 | 0.3 |
| ParallaxLayer-3 | 0.4 | 0.4 |
| ParallaxLayer-2 | 0.5 | 0.5 |
| ParallaxLayer-1 | 0.6 | 0.6 |

### Tropics

| Camada | Scale X | Scale Y |
|---|---:|---:|
| ParallaxLayer-5 | 0.0 | 0.0 |
| ParallaxLayer-4 | 0.1 | 0.05 |
| ParallaxLayer-3 | 0.2 | 0.1 |
| ParallaxLayer-2-Water | 0.3 | 0.15 |

### Winter

| Camada | Scale X | Scale Y |
|---|---:|---:|
| ParallaxLayer-3 | 0.1 | 0.05 |
| ParallaxLayer-2 | 0.2 | 0.1 |
| ParallaxLayer-1 | 0.3 | 0.15 |

Em Grassland e Autumn Forest, as escalas crescem de 0.1 até 0.6 nos dois eixos, produzindo uma separação clara entre os planos. Em Tropics e Winter, o eixo Y foi reduzido pela metade em relação ao X nas camadas móveis. Esse ajuste foi feito para tornar o movimento vertical mais controlado.

## 3. Área secreta

A estrutura usada para esconder uma passagem aparece nas cena de Winter por meio de um TileMapLayer chamado `TerrainFake`. 

## 4. A câmera

Foi escolhida a opção de câmera como cena própria. A cena Camera2D possui um script que procura o jogador pelo grupo `player` e passa a acompanhar a posição global dele. Essa abordagem permite reutilizar a mesma câmera nas diferentes fases e mantém o acompanhamento separado da implementação do personagem.

Se a câmera fosse filha do personagem, a configuração seria mais simples e o acompanhamento aconteceria naturalmente pela hierarquia. Em troca, seria perdida parte da independência da câmera e da facilidade de localizar ou substituir o alvo sem acoplar o sistema diretamente ao nó do jogador.

## 5. A transição entre as fases

A transição foi implementada como uma entidade reutilizável chamada `levelEnd`. Ela é uma `Area2D` com `CollisionShape2D` e utiliza um único script. O destino é definido pela variável exportada `next_level`, configurada em cada instância da cena, sem duplicar o script para cada fase.

A sequência principal configurada é Game para Forest, Forest para Tropics e Tropics para Winter. Em Winter existem dois `levelEnd`: um aponta para Tropics e outro retorna para Secret. 

## 6. O que travou e como foi depurado

Durante o desenvolvimento, tive dificuldade principalmente na configuração do efeito de parallax e no funcionamento da câmera. No início, o movimento das camadas do fundo não estava ficando como eu esperava, e a câmera também não acompanhava o personagem de forma adequada em algumas partes do cenário.

Para tentar resolver esses problemas, revisei as configurações do projeto e procurei tutoriais em vídeo na internet sobre parallax e câmera no Godot.
