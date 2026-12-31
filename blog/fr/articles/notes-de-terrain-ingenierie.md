La documentation explique le fonctionnement d’un système. Une note de terrain explique **comment l’équipe a appris quelque chose**, y compris les hypothèses invalidées, les commandes, les preuves et la décision qui a changé le résultat.

Cette distinction compte, car l’ingénierie de production est rarement une suite d’étapes propre. C’est une investigation.

## Ce que contient une note de terrain

Une note utile conserve cinq éléments :

1. Le problème observable.
2. L’environnement et ses contraintes.
3. L’hypothèse testée.
4. La commande, requête ou expérience minimale qui a produit une preuve.
5. La décision et ses limites restantes.

L’objectif n’est pas d’écrire davantage. Il faut conserver assez de preuves pour qu’un autre ingénieur puisse remettre en question la conclusion.

## Reproductible par défaut

Les commandes doivent préciser les versions, le nettoyage et les limites du résultat. Cette commande est plus utile qu’une capture d’écran :

```bash
docker compose up --build --abort-on-container-exit
```

Elle reste toutefois incomplète. Une note complète indique la version de Docker requise, le code de sortie attendu, les artefacts générés et les données utilisées par le test.

## Markdown comme source durable

Markdown fournit une source de vérité stable. Le site peut produire HTML, JSON-LD, RSS, les index de recherche, les flux linguistiques et les résumés lisibles par les machines sans déplacer l’écriture vers une base de données ou un éditeur propriétaire.

Le contenu reste révisable dans Git, traduisible par blocs contrôlés et portable si la technologie de publication évolue.

## Une publication, pas un flux

SQL From Hell en 2026 ne se limite pas à une base de données ou à un cloud. Son unité de travail est le problème d’ingénierie : données incompatibles avec le modèle, concurrence en production, conteneurs qui échouent dans CI, systèmes d’IA difficiles à évaluer ou décisions d’architecture coûteuses à inverser.

Les archives conservent le contexte historique. Les nouveaux articles privilégient les versions actuelles, les vérifications reproductibles, les limites de coût explicites et les preuves solides.