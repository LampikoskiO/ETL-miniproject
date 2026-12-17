# European Labour Market & Economic Indicators — ETL Mini-Project

A data engineering project developed as part of the Week 8 ETL mini-project. This project aims to build a reproducible data pipeline that transforms heterogeneous European labour market and economic datasets from four different API into structured, analysis-ready data.

## Project overview

Comparing unemployment across countries requires more than combining CSV files. National datasets differ in language, file structure, reporting frequency, demographic categories and numeric formats. This project preserves source data while progressively improving consistency, quality and analytical usability.

The primary objective is to compare quarterly unemployment rates across Finland, Sweden and Switzerland, with education, GDP and inflation indicators providing additional socioeconomic context.

> **Project status: Completed — 17 December 2026**

The ETL pipeline, SQL implementation, Power BI reporting and final project presentation have been completed. The final deliverables are available in this repository. See the Final Project Delivery section for the current completion status.

## Data sources

| Source | Dataset | Purpose |
| --- | --- | --- |
| Tilastokeskus | Unemployment | Labour market analysis |
| Statistiska Centralbyrån (SCB) | Unemployment | Labour market analysis |
| Swiss Statistics Portal | Unemployment | Labour market analysis |
| EuroStat | Education, GDP and inflation | Socioeconomic context |
| Supplementary Swiss GDP data | GDP | Swiss macroeconomic coverage |

The pipeline consumes CSV snapshots stored under `ETL/data/source_data/`. The unemployment datasets target 2010-Q1 through 2026-Q3, with gender breakdowns and three age categories: total, 15–24 and 55–64. Education is annual rather than quarterly.

## Data architecture

```mermaid
flowchart TD
    A[Source CSV files] --> B[Bronze: archive and raw Parquet]
    B --> C[Silver: cleaning and harmonization]
    C --> D[Gold: dimensions and fact tables]
    D --> E[SQL loading]
    E --> F[Power BI reporting]
    R[Notebook orchestrator] -.-> B
    R -.-> C
    R -.-> D
    R -.-> E
    B -.-> L[JSONL execution log]
    C -.-> L
    D -.-> L
    R -.-> L
```

| Layer | Responsibility |
| --- | --- |
| Source | Store original CSV datasets. |
| Bronze | Archive source files, preserve raw values and add ingestion metadata. |
| Silver | Clean, harmonize, aggregate and validate records. |
| Gold | Produce analysis-ready dimension and fact tables. |
| SQL | Load analytical outputs for downstream consumption. |
| Power BI | Intended reporting and visualization layer. |

### Bronze — ingestion and traceability

Four ingestion notebooks process Eurostat, Finland, Sweden and Switzerland. They accommodate source-specific CSV formats, archive source files and produce Parquet datasets with lineage metadata: `source_file`, `source_row` and `ingested_at`.

### Silver — transformation and harmonization

| Notebook | Main transformations |
| --- | --- |
| `silver_finland.ipynb` | Standardizes demographics and aggregates monthly unemployment observations into quarterly rates. |
| `silver_sweden.ipynb` | Standardizes categories and dates, forward-fills missing monthly rates within demographic groups and aggregates to quarters. |
| `silver_switzerland.ipynb` | Translates demographic labels, harmonizes quarterly observations and aligns them with the expected demographic grid. |
| `silver_eurostat.ipynb` | Harmonizes economic and education datasets, incorporates supplementary Swiss GDP, separates rejected and duplicate records, aggregates monthly inflation to quarters and prepares annual education data. |

The common unemployment grain is one row per country, quarter, gender and age group. Rates are represented as decimals. Missing observations should be distinguished from zero unemployment.

Eurostat additionally produces quality-control Parquet files for rejected records, duplicates and quality counts. Validation is performed using notebook-specific checks, including key uniqueness, value ranges, schema checks and saved-file row counts where implemented.

### Gold — analytical tables

The Gold layer produces four Parquet files in `ETL/data/gold/`.

| Table | Notebook | Grain / content |
| --- | --- | --- |
| `DimDate.parquet` | `gold_dimdate.ipynb` | One row per quarter; `year_quarter`, `year`, `quarter` (67 quarters). |
| `FactUnemployment.parquet` | `gold_unemployment.ipynb` | Country, quarter, gender and age group; unemployment rate. The expected grid contains 1,809 combinations. |
| `FactEducation.parquet` | `gold_facteducation.ipynb` | Country, year, gender and age group; separate bachelor and master degree measures. |
| `FactMacroeconomics.parquet` | `gold_gdp_inflation.ipynb` | Country and quarter; GDP and inflation measures. |

Unemployment and macroeconomic facts share the `country` and `year_quarter` fields. Education is annual and must be compared at the appropriate time grain to avoid double counting. GDP values should not be assumed to share a common currency or unit without checking the source definitions.

### SQL and reporting

`to_sql.ipynb` is included as the final step of the default orchestration sequence. Configure the database connection and any additional dependencies required by that notebook before executing it. Power BI is the downstream reporting target; report completion and database connectivity are not verified here.

## Technology stack

| Technology | Role |
| --- | --- |
| Python / pandas | Data ingestion, cleaning, transformation and aggregation |
| Apache Parquet / PyArrow | Columnar data storage |
| Jupyter Notebook | Modular ETL development |
| nbformat / nbclient | Sequential notebook orchestration |
| pathlib / shutil | File management and source archiving |
| JSON Lines | Append-only execution logging |
| SQL / Power BI | Downstream storage and reporting |
| Git / GitHub | Version control and collaboration |

## Repository structure

Key files and directories:

```text
ETL-miniproject/
├── ETL/
│   ├── run_pipeline.ipynb
│   ├── bronze_eurostat.ipynb
│   ├── bronze_finland.ipynb
│   ├── bronze_sweden.ipynb
│   ├── bronze_switzerland.ipynb
│   ├── silver_eurostat.ipynb
│   ├── silver_finland.ipynb
│   ├── silver_sweden.ipynb
│   ├── silver_switzerland.ipynb
│   ├── gold_dimdate.ipynb
│   ├── gold_facteducation.ipynb
│   ├── gold_gdp_inflation.ipynb
│   ├── gold_unemployment.ipynb
│   ├── to_sql.ipynb
│   ├── data/
│   │   ├── source_data/
│   │   ├── bronze/
│   │   ├── silver/
│   │   └── gold/
│   │       ├── DimDate.parquet
│   │       ├── FactEducation.parquet
│   │       ├── FactMacroeconomics.parquet
│   │       └── FactUnemployment.parquet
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

Use Python 3.12 or newer (the notebooks include Python 3.12-style f-strings). From the repository root, install the core notebook and Parquet dependencies:

```bash
python -m pip install pandas pyarrow jupyter nbformat nbclient
cd ETL
jupyter notebook
```

Open `run_pipeline.ipynb` and run all cells. Ensure the source CSV files are available and the selected Jupyter kernel has the dependencies installed. For a full run including SQL, configure `to_sql.ipynb` first.

### Pipeline parameters

The first cell of `run_pipeline.ipynb` defines:

```python
bronze_stages = None
silver_stages = None
gold_stages = None
pipeline_root = None
kernel_name = "python3"
```

`None` selects every notebook in the corresponding layer. By default, the pipeline root is the current working directory, which should be `ETL/`. For scheduled execution, provide the absolute path to that directory and ensure it is on the Python import path.

The default execution order is Bronze → Silver → Gold → SQL. Each child notebook runs in a fresh kernel with a 60-second timeout per cell. The runner stops on an exception, records the failure and displays the log in a `finally` block.

To run only a consecutive subset of a layer, provide its notebook filenames in their default order. For example, to omit SQL while running all Gold transformations:

```python
gold_stages = [
    "gold_dimdate.ipynb",
    "gold_facteducation.ipynb",
    "gold_gdp_inflation.ipynb",
    "gold_unemployment.ipynb",
]
```

The main runner still executes the other layers. To rerun just one notebook, open it directly or call the relevant runner function after loading its definition. Ensure all prerequisite input files already exist.

## Logging and monitoring

Execution events are appended to `ETL/logs/runs.jsonl` using the shared `support/pipeline_support.py` module. The orchestrator records notebook starts and failures; individual notebooks record successful outputs and dataset-specific warnings or failures.

| Field | Meaning |
| --- | --- |
| `timestamp` | UTC event time in the updated logging helper |
| `stage` | `bronze`, `silver` or `gold` (including SQL in the current runner) |
| `notebook` | Notebook filename |
| `status` | `started`, `success`, `failed` or `warning` |
| `file_count` | Input files processed, where recorded |
| `row_count` | Output rows written, where recorded |
| `reason` | Failure or warning explanation |
| Additional metrics | Accepted, rejected, duplicate or missing records, where applicable |

Example event (illustrative):

```json
{"timestamp":"2026-12-17T09:00:00+00:00","stage":"gold","notebook":"gold_dimdate.ipynb","status":"success","file_count":0,"row_count":67}
```

From a notebook running in `ETL/`, inspect the execution history using the updated logging helper:

```python
from pathlib import Path
from support.pipeline_support import display_log

WORK = Path.cwd()
display_log(WORK)
display_log(WORK, stage="silver")
display_log(WORK, status="failed")
```

Historical events may retain older field names. A failure can be recorded by both the child notebook and the orchestrator. Logs are execution history, not a guarantee of data completeness.

## Project status

| Component | Status |
| --- | --- |
| Bronze ingestion — four source groups | Implemented |
| Silver transformations — all four notebooks | Implemented |
| Cross-country unemployment harmonization | Implemented |
| Gold dimension and three fact tables | Implemented |
| End-to-end notebook orchestration | Implemented |
| Standardized JSONL logging | Implemented in updated notebooks |
| SQL loading | Included in orchestration; environment-dependent |
| Power BI reporting | Completed |

The project demonstrates reproducible ingestion, source traceability, layered storage, cross-country data harmonization, analytical modeling, data quality validation, execution monitoring and collaborative version control.

## Final Project Delivery

As of 17 December 2026, the ETL mini-project is complete, including the data pipeline, SQL integration, Power BI reporting and final presentation.

### Power BI reporting

The completed Power BI report enables cross-country comparisons between Finland, Sweden and Switzerland, focusing on:

- Unemployment trends over time
- Differences between age groups and genders
- Education levels
- GDP and inflation trends

[European Labour Market Report (.pbix)](powerbi/European%20Labour%20Market%20Report.pbix)

### Final presentation

[Download the final project presentation (.pptx)](presentation/ETL%20Mini%20Project%20-%20European%20Labour%20Market.pptx)

### Conclusion

The project demonstrates a complete data engineering workflow, from heterogeneous source data to structured analytical datasets and interactive business intelligence reporting.
