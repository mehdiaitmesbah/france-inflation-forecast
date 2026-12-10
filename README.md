# Modélisation et prévision de l’inflation en France

Dans le cadre de mon Master 1 en économie appliquée à l’Université Paris Cité, j’ai étudié l’évolution des prix à la consommation en France. Pour cette réanalyse individuelle, j’ai cherché à savoir si les modèles de séries temporelles prévoyaient mieux l’inflation à un an qu’une règle simple qui reprend le dernier taux connu.

**Mehdi Aït-Mesbah** · R · 64 observations annuelles · 1960–2023

[Rapport en deux pages](rapport.pdf) · [Code R](scripts/analysis.R) · [Données](data/inflation_france.csv) · [Prévisions annuelles](resultats/retrospective.csv)

## Les modèles améliorent-ils la prévision ?

Sur les 20 années évaluées, **le dernier taux connu donne la plus faible erreur absolue moyenne**. L’écart avec AR(1) est de 0,028 point de pourcentage. Les deux méthodes sous-estiment notamment la hausse de 2022.

![Comparaison des prévisions à un an avec le taux observé de 2004 à 2023](resultats/comparaison.png)

| Méthode | MAE | RMSE |
|---|---:|---:|
| Dernier taux connu | **0,856** | **1,225** |
| AR(1) | 0,884 | 1,259 |
| MA(1) | 0,888 | 1,266 |
| ARMA(1,1) | 0,886 | 1,273 |

La MAE mesure l’erreur absolue moyenne. La RMSE donne davantage de poids aux grandes erreurs. Les deux s’expriment en points de pourcentage. Ce classement décrit une période courte et ne garantit pas qu’une méthode restera supérieure.

## Démarche

- **Exploration.** Le taux annuel moyen atteint 4,07 %, la médiane 2,65 %. Le pic de 1974 atteint 13,65 %. La fréquence annuelle ne permet pas d’identifier une saisonnalité au sein d’une année.
- **Stationnarité.** Le test de Dickey-Fuller augmenté avec constante et un retard donne −1,83 sur le taux et −5,60 sur sa différence première. Avec une valeur critique approximative de −2,9 à 5 %, la racine unitaire est rejetée uniquement après différenciation. Les graphiques ACF et PACF permettent d’examiner les dépendances aux premiers retards.
- **Modélisation.** Les trois modèles sont ajustés par maximum de vraisemblance sur les variations annuelles du taux, sans dérive. La variation prévue est ajoutée au dernier taux observé pour retrouver un taux en %.
- **Validation temporelle.** Pour prévoir 2004, l’apprentissage utilise 1960–2003. La fenêtre s’élargit ensuite d’une observation chaque année, jusqu’à la prévision de 2023. Les mêmes dates servent à comparer les quatre méthodes. Il s’agit d’une simulation rétrospective sur une série figée, sans historique des révisions.
- **Diagnostics.** Sur la série complète, MA(1) minimise l’AIC, tandis qu’AR(1) obtient la meilleure MAE des trois modèles ajustés. Ces critères mesurent respectivement la qualité d’ajustement pénalisée et la précision hors échantillon.

[Historique](resultats/historique.png) · [Histogramme, ACF et PACF](resultats/diagnostics.png) · [Tests sur les résidus et critères AIC/BIC](resultats/diagnostics.csv) · [Scores](resultats/scores.csv)

## Exercice de prévision pour 2024

En utilisant uniquement les valeurs disponibles dans le fichier jusqu’en 2023, AR(1) donne **4,85 %** pour 2024. L’intervalle prédictif nominal à 95 % s’étend de **1,92 % à 7,78 %**. Il repose sur une approximation gaussienne fragile au vu du test de Shapiro-Wilk. L’exercice ne tient pas compte de chocs futurs sur l’énergie ou des décisions de politique économique.

[Prévisions historiques des trois modèles](resultats/prevision_2024.csv)

## Reproduire les résultats

Depuis la racine du dépôt, exécuter dans R ou RStudio avec R 4.5.0 ou une version compatible. Aucun package supplémentaire n’est nécessaire pour l’analyse.

```r
source("scripts/analysis.R", encoding = "UTF-8")
```

Le script appelle [figures.R](scripts/figures.R) et produit les CSV, les graphiques et le rapport. Le texte du rapport commente la série 1960–2023. Le [carnet R Markdown](inflation.Rmd) permet aussi de parcourir ces étapes avec knitr et rmarkdown. [Environnement d’exécution](resultats/session.txt).

## Source

[Banque mondiale, inflation en France, prix à la consommation (% annuel)](https://data.worldbank.org/indicator/FP.CPI.TOTL.ZG?locations=FR), indicateur FP.CPI.TOTL.ZG. Les métadonnées du classeur citent les Statistiques financières internationales et autres fichiers du FMI. Le CSV reprend les années et les taux du classeur fourni pour le projet, sans actualisation. La colonne inflation_pct est exprimée en pourcentage.
