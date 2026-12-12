# Tarification RC automobile : GLM vs XGBoost

Modélisation de la prime pure d'un portefeuille de responsabilité civile automobile selon l'approche **fréquence × sévérité**, et comparaison de deux méthodes : les **modèles linéaires généralisés (GLM)** et le **gradient boosting (XGBoost)**.

Projet réalisé dans le cadre du cours de tarification du Master Actuariat de l'**ISFA** (Lyon), année 2025–2026.

**Auteurs :** Joannie Jatsa Feugho, Gildas Ketchatcham, Dibal Pandi Moussodji-Moudouhi
**Langage :** R (R Markdown)

---

## Objectif

Estimer la prime pure (coût espéré des sinistres par année d'assurance) et répondre à une question concrète de tarification : **un modèle de Machine Learning fait-il mieux qu'un GLM actuariel classique ?** On les compare sur la calibration, l'erreur de prédiction et le pouvoir discriminant.

## Données

Jeu de données public **freMTPL** (French Motor Third-Party Liability), package R `CASdatasets` :

- `freMTPLfreq` : 413 169 polices, avec les caractéristiques de risque et le nombre de sinistres ;
- `freMTPLsev` : 16 181 sinistres et leurs montants, reliés aux polices par `PolicyID`.

Les variables explicatives sont la puissance du véhicule, l'âge du véhicule, l'âge du conducteur, la marque, le carburant, la région et la densité de population. **96,3 % des polices n'ont aucun sinistre** : les données ont un fort excès de zéros.

## Démarche

### 1. Préparation des données

- Agrégation des sinistres par police, puis jointure des deux tables.
- Plafonnement de l'exposition à 1 an et de l'âge du véhicule.
- Calcul des indicateurs du portefeuille : fréquence (~7 %), sévérité moyenne (~2 130 €) et prime pure.

### 2. Segmentation de la sinistralité en trois composantes

- **Sinistres forfaitaires IRSA-IDA** : repérés par les pics de la distribution des coûts (montants entre 1 100 € et 1 300 €, soit 7 036 sinistres). Ils sont modélisés à part parce que leur coût vient d'une convention, pas d'un processus continu.
- **Sinistres graves** : seuil de 35 431,5 € (quantile à 99,5 %), confirmé par la *mean excess function*. La part au-delà du seuil est modélisée séparément.
- **Sinistres attritionnels** : tous les autres coûts, écrêtés au seuil.

### 3. Modèles GLM

- **Fréquence :** régression de Poisson avec lien log et offset d'exposition. Le modèle de Poisson est comparé au Poisson à inflation de zéros (ZIP) par AIC et test de Vuong.
- **Sévérité :** lois Gamma et Log-Normale, avec correction du biais de retransformation pour la Log-Normale.
- **Sélection des variables :** méthode ascendante par critère BIC, après regroupement des modalités à partir d'une analyse univariée.
- **Contrôle des corrélations** entre variables : test du Chi-2 et V de Cramer.
- Échantillons d'apprentissage et de test (80/20), séparés au niveau de la police.

### 4. Modèles XGBoost

- Six sous-modèles : trois de fréquence (`count:poisson`) et trois de sévérité (`reg:gamma`).
- Nombre d'itérations choisi par **validation croisée à 5 plis** avec arrêt précoce.
- Recalibration globale du niveau de prime sur l'échantillon d'apprentissage.

### 5. Comparaison

Ratio observé / prédit, MAE, RMSE, **indice de Gini normalisé**, **courbe de Lorenz**, **double lift chart** et distribution des primes prédites.

## Résultats (échantillon de test)

| Critère | GLM | XGBoost |
|---|---|---|
| Ratio observé / prédit | **0,946** | 0,822 |
| MAE (€) | **581,50** | 637,20 |
| RMSE (€) | 64 051 | 64 050 |
| Gini normalisé | **0,210** | −0,005 |

**Le GLM l'emporte sur ce jeu de données :** il est mieux calibré, son erreur moyenne est plus faible et il a un vrai pouvoir discriminant. XGBoost ne classe pas mieux les assurés qu'un tri aléatoire. L'explication la plus probable est le surapprentissage sur les sinistres graves, trop rares (81 observations) pour que le modèle généralise.

**Recommandation :** une approche hybride. Le GLM sert de modèle de tarification officiel, parce qu'il est interprétable et que ses paramètres peuvent être justifiés. XGBoost sert d'outil complémentaire, pour détecter des interactions entre variables et des sous-populations à risque.

**À retenir :** le Machine Learning ne surpasse pas automatiquement les méthodes actuarielles classiques. Le résultat dépend du volume de données, de la rareté des événements à modéliser et de la qualité de la validation.

## Limites et pistes d'amélioration

- Très peu de sinistres graves : les estimations de cette composante sont instables.
- Les montants ne sont pas revalorisés au niveau actuel (base « as-if », par exemple avec l'indice NAFF).
- Un zonier géographique (altitude, superficie, sinistralité régionale) a été envisagé, mais il n'est pas intégré.
- Variables qui pourraient être ajoutées : bonus-malus, données télématiques.

## Structure du dépôt

```
├── tarification_rc_auto_glm_xgboost.Rmd   # code complet de l'étude
├── install_packages.R                     # installation des packages
└── README.md
```

## Exécuter le projet

1. Ouvrir le projet dans RStudio.
2. Lancer `install_packages.R` une seule fois.
3. Exécuter `tarification_rc_auto_glm_xgboost.Rmd` (ou le compiler en HTML avec *Knit*).

Les résultats peuvent légèrement varier selon la version des packages. Les chiffres ci-dessus viennent du rapport final du projet.
