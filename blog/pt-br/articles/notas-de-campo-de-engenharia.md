A documentação explica como um sistema funciona. Uma nota de campo explica **como a equipe aprendeu algo**, incluindo as hipóteses que falharam, os comandos executados, as evidências e a decisão que mudou o resultado.

Essa diferença importa porque engenharia de produção raramente é uma sequência limpa de passos. É uma investigação.

## O que pertence a uma nota de campo

Uma nota de campo útil preserva cinco elementos:

1. O problema observável.
2. O ambiente e suas restrições.
3. A hipótese testada.
4. O menor comando, consulta ou experimento que produziu evidência.
5. A decisão e suas limitações restantes.

O objetivo não é escrever mais. É manter evidência suficiente para que outro engenheiro possa contestar a conclusão.

## Reproduzível por padrão

Os comandos devem incluir versões, limpeza e os limites do resultado. Um comando como este é mais útil do que uma captura de tela:

```bash
docker compose up --build --abort-on-container-exit
```

Ainda assim, ele está incompleto. Uma nota completa registra a versão necessária do Docker, o código de saída esperado, os artefatos gerados e os dados usados no teste.

## Markdown como fonte durável

Markdown oferece uma fonte de verdade estável. O site pode gerar HTML, JSON-LD, RSS, índices de pesquisa, feeds por idioma e resumos para máquinas sem transferir a escrita para um banco de dados ou editor proprietário.

O conteúdo continua revisável no Git, traduzível em blocos controlados e portátil caso a tecnologia de publicação mude.

## Uma publicação, não um feed

O SQL From Hell em 2026 não se limita a um banco de dados ou a uma nuvem. Sua unidade de trabalho é o problema de engenharia:

- dados que não correspondem ao modelo;
- uma consulta que falha apenas com concorrência de produção;
- um container que funciona localmente, mas falha no CI;
- um sistema de IA cuja saída não pode ser avaliada;
- uma decisão arquitetural fácil de implementar e cara de reverter.

O arquivo continua disponível como contexto histórico. Os novos artigos priorizam versões atuais, verificações reproduzíveis, limites de custo explícitos e evidência que resiste à primeira revisão.