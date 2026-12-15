# European Labour Market & Economic Indicators — ETL Mini-Project

A data engineering project developed as part of the Week 8 ETL mini-project. This project aims to build a reproducible data pipeline that transforms heterogeneous datasets from four different API into structured, analysis-ready data.

## Project overview

Comparing unemployment across countries is not simply a matter of combining CSV files. National datasets can differ in language, file structure, reporting frequency, age categories and numeric formats. This project addresses these challenges through a layered Extract, Transform and Load (ETL) architecture, preserving source data while progressively improving consistency and usability.

The primary analytical objective is to enable comparisons of quarterly unemployment rates across Finland, Sweden and Switzerland, with Eurostat education, GDP and inflation indicators providing additional socioeconomic context.

## Data sources

| Source | Dataset | Purpose |
| --- | --- | --- |
| Finland | Unemployment data | Cross-country labour market analysis |
| Sweden | Unemployment data | Cross-country labour market comparison |
| Switzerland | Unemployment data | Cross-country labour market comparison |
| Eurostat | Education, GDP and inflation | Economic and educational context |

Source CSV files are included under `ETL/data/source_data/`. The implemented Finnish and Swiss Silver transformations target the period from 2010-Q1 to 2026-Q3 and focus on total, youth (15–24) and older (55–64) age groups, with gender breakdowns.

## Data architecture

The project follows the **Medallion Architecture**, separating raw ingestion, data standardization and downstream analytical preparation.

```mermaid
flowchart TD
    A["Source CSV files"] --> B["Bronze: raw archive and Parquet"]
    B --> C["Silver: cleaning and standardization"]
    C --> D["Gold: integrated analytical data (planned)"]
    D --> E["SQL and Power BI (planned)"]
```

| Layer | Responsibility |
| --- | --- |
| Source | Store original CSV datasets. |
| Bronze | Archive source files, add ingestion metadata and convert records to Parquet. |
| Silver | Clean and standardize fields, transform reporting periods, filter relevant categories and validate outputs. |
| Gold | Prepare integrated datasets for analytical consumption (planned). |

### Bronze — ingestion and traceability

The Bronze notebooks preserve original CSV files and produce Parquet copies with source metadata: `source_file`, `source_row` and `ingested_at`. Country-specific readers accommodate differences in source file formatting.

### Silver — transformation and harmonization

The implemented Silver notebooks for Finland and Switzerland prepare quarterly unemployment data for cross-country analysis:

- Convert unemployment percentages to decimal rates.
- Derive year and quarter fields and select relevant demographic categories.
- Aggregate Finnish monthly observations into quarterly averages.
- Translate Swiss French demographic labels into English and join observations to an expected country–quarter–gender–age grid.
- Check output schemas and row counts after writing Parquet files, with additional country-specific data quality checks.

The intended common analytical grain is one observation per country, year, quarter, gender and age group. Full schema harmonization across countries is still in progress.

### Gold — analytical consumption (planned)

The Gold layer is intended to integrate standardized labour market datasets with socioeconomic indicators and prepare data for SQL analysis and Power BI reporting.

## Technology stack

| Technology | Role |
| --- | --- |
| Python | ETL development and automation |
| pandas | Data cleaning, transformation and aggregation |
| Apache Parquet | Columnar data storage |
| Jupyter Notebook | Modular ETL development |
| nbformat / nbclient | Sequential notebook orchestration |
| pathlib / shutil | File management and source archiving |
| JSON Lines | Append-only execution logging |
| Git / GitHub | Version control and collaboration |

## Repository structure

```text
ETL-miniproject/
├── ETL/
│   ├── bronze_pipeline.ipynb
│   ├── bronze_eurostat.ipynb
│   ├── bronze_finland.ipynb
│   ├── bronze_sweden.ipynb
│   ├── bronze_switzerland.ipynb
│   ├── silver_pipeline.ipynb
│   ├── silver_finland.ipynb
│   ├── silver_switzerland.ipynb
│   ├── data/
│   │   ├── source_data/
│   │   ├── bronze/
│   │   ├── silver/
│   │   ├── dimensions/
│   │   └── gold/
│   ├── logs/
│   │   └── runs.jsonl
│   └── support/
│       └── pipeline_support.py
├── sql/
├── powerbi/
├── presentation/
└── README.md
```

## Getting started

Install the Python dependencies in your working environment:

```bash
python -m pip install pandas pyarrow jupyter nbformat nbclient
```

From the repository root, start Jupyter in the ETL directory:

```bash
cd ETL
jupyter notebook
```

1. Open `bronze_pipeline.ipynb` and run all cells to execute the four Bronze stages sequentially.
2. Open `silver_pipeline.ipynb` and set `stage_names` to the implemented Silver notebook you want to execute, for example:

   ```python
   stage_names = ["silver_finland.ipynb"]
   ```

   Run all cells, then repeat with `["silver_switzerland.ipynb"]`.

3. Inspect the generated Parquet files in `data/silver/` and execution events in `logs/runs.jsonl`.

The default Silver runner references four notebooks, but the current repository snapshot contains only the Finland and Switzerland transformations. Run them individually until the remaining stages are available.

## Project status

| Component | Status |
| --- | --- |
| Bronze ingestion — all four sources | Implemented |
| Silver — Finland and Switzerland | Implemented |
| Silver — Sweden and Eurostat | Pending in this repository snapshot |
| Notebook orchestration and logging | Implemented |
| Cross-country schema harmonization | In progress |
| Gold, SQL and Power BI | Planned |

This project demonstrates practical data engineering fundamentals: reproducible ingestion, source traceability, layered storage, data transformation, validation, notebook orchestration and collaborative version control.
