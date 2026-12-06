# Olist E-Commerce Data Warehouse & ETL

> Projet académique de Business Intelligence basé sur le dataset public
> **Brazilian E-Commerce (Olist)**.\
> **Statut :** ETL et Data Warehouse réalisés. La partie Power BI sera
> ajoutée ultérieurement.

------------------------------------------------------------------------

## 1. Présentation du projet

L'objectif de ce projet est de construire un processus ETL permettant de
charger, nettoyer et transformer les données Olist, puis de les
organiser dans un **Data Warehouse** basé sur un modèle dimensionnel en
étoile (*Star Schema*).

Le Data Warehouse `Olist_DWH` servira ensuite de source de données pour
les analyses et les tableaux de bord Power BI.

## 2. Architecture générale

``` text
9 fichiers CSV Olist
        |
        v
Olist_Staging
(Données brutes - schéma stg)
        |
        v
CLEAN_Transform_All
(Nettoyage et transformations)
        |
        v
Données Clean
        |
        v
Olist_DWH
(Dimensions + table de faits)
        |
        v
Power BI
(À réaliser)
```

## 3. Technologies utilisées

-   **SQL Server** : stockage des bases de données.
-   **SQL Server Management Studio (SSMS)** : création, administration
    et validation des bases.
-   **Visual Studio + SQL Server Integration Services (SSIS)** :
    développement et exécution des packages ETL.
-   **Power BI** : étape de reporting et de visualisation prévue après
    la réalisation du Data Warehouse.

## 4. Structure des packages SSIS

Les quatre packages développés sont organisés comme suit :

  -----------------------------------------------------------------------
  Package                             Rôle
  ----------------------------------- -----------------------------------
  `STG_Load_All.dtsx`                 Chargement des 9 fichiers CSV dans
                                      la base `Olist_Staging`.

  `CLEAN_Transform_All.dtsx`          Nettoyage, conversion et
                                      préparation des données issues du
                                      Staging.

  `DWH_Load_Dimensions.dtsx`          Chargement des dimensions du Data
                                      Warehouse.

  `DWH_Load_Facts.dtsx`               Chargement de `Fact_Sales` avec les
                                      clés substituts récupérées par les
                                      transformations Lookup.
  -----------------------------------------------------------------------

### Ordre d'exécution

1.  `STG_Load_All.dtsx`
2.  `CLEAN_Transform_All.dtsx`
3.  `DWH_Load_Dimensions.dtsx`
4.  `DWH_Load_Facts.dtsx`

Le package `MASTER_Package.dtsx` peut être utilisé pour orchestrer ces
quatre étapes dans cet ordre, à condition qu'il soit présent et
configuré dans le projet SSIS.

## 5. Modèle dimensionnel --- Star Schema

Le Data Warehouse contient quatre tables de dimensions et une table de
faits.

### Tables de dimensions

  -----------------------------------------------------------------------
  Table                               Rôle
  ----------------------------------- -----------------------------------
  `Dim_Customer`                      Informations descriptives sur les
                                      clients.

  `Dim_Product`                       Informations sur les produits et
                                      leurs catégories.

  `Dim_Seller`                        Informations sur les vendeurs.

  `Dim_Date`                          Informations calendaires utilisées
                                      pour l'analyse temporelle.
  -----------------------------------------------------------------------

### Table de faits

  -----------------------------------------------------------------------
  Table                   Grain                   Mesures / informations
  ----------------------- ----------------------- -----------------------
  `Fact_Sales`            Une ligne par article   `price`,
                          de commande (*order     `freight_value`,
                          item*).                 `quantity`,
                                                  identifiants de
                                                  commande et clés
                                                  étrangères vers les
                                                  dimensions.

  -----------------------------------------------------------------------

Les colonnes `customer_key`, `product_key`, `seller_key` et `date_key`
de `Fact_Sales` sont des clés étrangères vers les dimensions
correspondantes.

### Diagramme du Star Schema

**Emplacement prévu pour l'image :**

Enregistrer l'image du schéma dans le dépôt avec le chemin suivant :

`docs/images/star_schema.png`

Puis conserver la ligne Markdown ci-dessous pour afficher
automatiquement le diagramme dans GitHub :

![Olist Star Schema](docs/images/star_schema.png)


## 6. Principe des transformations Lookup

Dans le package `DWH_Load_Facts.dtsx`, les transformations Lookup
permettent de retrouver les clés substituts des dimensions à partir des
clés métier présentes dans les données sources.

  Lookup     Clé métier recherchée   Clé récupérée
  ---------- ----------------------- ----------------
  Customer   `customer_id`           `customer_key`
  Product    `product_id`            `product_key`
  Seller     `seller_id`             `seller_key`
  Date       `purchase_date`         `date_key`

Les clés récupérées sont ajoutées aux lignes de données avant leur
insertion dans `Fact_Sales`. Les lignes sans correspondance doivent être
contrôlées et traitées séparément afin d'éviter l'insertion de clés
étrangères invalides.

## 7. Résultats de validation

Les comptages suivants ont été observés après le chargement du Data
Warehouse :

  Table              Nombre de lignes
  ---------------- ------------------
  `Dim_Customer`               99 441
  `Dim_Product`                32 951
  `Dim_Seller`                  3 095
  `Dim_Date`                      774
  `Fact_Sales`                112 650

Les contrôles effectués sur `Fact_Sales` ont également retourné :

-   Doublons sur la combinaison `(order_id, order_item_id)` : **0**
-   Clients sans correspondance dans `Dim_Customer` : **0**
-   Prix ou frais de livraison négatifs : **0**
-   Lignes avec une clé étrangère manquante parmi les quatre clés
    vérifiées : **0**

Ces résultats correspondent aux exécutions et requêtes de validation
réalisées pendant le développement.

## 8. Prérequis et exécution

### Prérequis

-   SQL Server et SSMS installés.
-   Visual Studio avec l'extension **SQL Server Integration Services
    Projects**.
-   Les 9 fichiers CSV Olist disponibles dans le chemin configuré dans
    les Flat File Connections.
-   Les bases et tables nécessaires créées avant l'exécution des
    packages.

### Exécution

1.  Ouvrir la solution SSIS dans Visual Studio.
2.  Vérifier les chemins des fichiers CSV et les connexions aux bases
    SQL Server.
3.  Vérifier que les tables Staging, Clean et DWH existent.
4.  Exécuter les packages dans l'ordre indiqué dans la section 4, ou
    lancer le Master Package s'il est configuré.
5.  Contrôler les volumes chargés et les règles de qualité dans SSMS.

> **Attention :** si les packages utilisent `TRUNCATE TABLE` ou un
> rechargement complet, leur réexécution remplace les données déjà
> présentes dans les tables concernées. Vérifier les tâches de
> préparation avant de relancer le pipeline.

## 9. Partie Power BI --- À compléter

Cette section sera complétée après la réalisation du rapport Power BI.

Éléments prévus :

-   Connexion de Power BI à la base `Olist_DWH`.
-   Importation des dimensions et de `Fact_Sales`.
-   Vérification et configuration des relations du modèle.
-   Création des mesures DAX et des indicateurs KPI.
-   Création des pages de rapport et des visualisations.
-   Ajout de captures d'écran du Dashboard final.

### Captures d'écran Power BI

Ajouter les images dans `docs/images/`, puis les référencer ici. Exemple
:

``` markdown
![Power BI Dashboard](docs/images/power_bi_dashboard.png)
```

## 10. Organisation suggérée du dépôt

``` text
Olist-Data-Warehouse/
├── README.md
├── Data/
│   └── Raw_CSV/
├── SSIS/
│   └── Packages/
│       ├── STG_Load_All.dtsx
│       ├── CLEAN_Transform_All.dtsx
│       ├── DWH_Load_Dimensions.dtsx
│       ├── DWH_Load_Facts.dtsx
│       └── MASTER_Package.dtsx
├── SQL/
│   ├── Create_Staging_db_Tables.sql
│   ├── Create_Clean_shema.sql
│   ├── Create_DWH_Tables.sql
└── docs/
    └── images/
        ├── star_schema.png
        └── power_bi_dashboard.png
```

------------------------------------------------------------------------

## Auteur

ILYAS SMAIN --- Olist E-Commerce Data Warehouse & ETL.
