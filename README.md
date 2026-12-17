\# European Labour Market & Economic Indicators — ETL Mini-Project

A data engineering project developed as part of the Week 8 ETL mini-project. This project aims to build a reproducible data pipeline that transforms heterogeneous European labour market and economic datasets from four different API into structured, analysis-ready data.

> **Project status: Completed — 17 December 2026**
>
> The ETL pipeline, SQL implementation, Power BI reporting and final project presentation have been completed. The final deliverables are available in this repository. See the Final Project Delivery section for the current completion status.
> 
\## Project overview

Comparing unemployment across countries requires more than combining CSV files. National datasets differ in language, file structure, reporting frequency, demographic categories and numeric formats. This project preserves source data while progressively improving consistency, quality and analytical usability.

The primary objective is to compare quarterly unemployment rates across Finland, Sweden and Switzerland, with education, GDP and inflation indicators providing additional socioeconomic context.

\## Data sources

\| Source | Dataset | Purpose |
\| --- | --- | --- |
\| Tilastokeskus | Unemployment | Labour market analysis |
\| Statistiska Centralbyrån (SCB) | Unemployment | Labour market analysis |
\| Swiss Statistics Portal | Unemployment | Labour market analysis |
\| EuroStat | Education, GDP and inflation | Socioeconomic context |
\| Supplementary Swiss GDP data | GDP | Swiss macroeconomic coverage |

The pipeline consumes CSV snapshots stored under \`ETL/data/source_data/\`. The unemployment datasets target 2010-Q1 through 2026-Q3, with gender breakdowns and three age categories: total, 15–24 and 55–64. Education is annual rather than quarterly.

\## Data architecture

\`\`\`mermaid
flowchart TD
&#x20;   A[Source CSV files] --> B[Bronze: archive and raw Parquet]
&#x20;   B --> C[Silver: cleaning and harmonization]
&#x20;   C --> D[Gold: dimensions and fact tables]
&#x20;   D --> E[SQL loading]
&#x20;   E --> F[Power BI reporting]
&#x20;   R[Notebook orchestrator] -.-> B
&#x20;   R -.-> C
&#x20;   R -.-> D
&#x20;   R -.-> E
&#x20;   B -.-> L[JSONL execution log]
&#x20;   C -.-> L
&#x20;   D -.-> L
&#x20;   R -.-> L
\`\`\`

\| Layer | Responsibility |
\| --- | --- |
\| Source | Store original CSV datasets. |
\| Bronze | Archive source files, preserve raw values and add ingestion metadata. |
\| Silver | Clean, harmonize, aggregate and validate records. |
\| Gold | Produce analysis-ready dimension and fact tables. |
\| SQL | Load analytical outputs for downstream consumption. |
\| Power BI | Intended reporting and visualization layer. |

\### Bronze — ingestion and traceability

Four ingestion notebooks process Eurostat, Finland, Sweden and Switzerland. They accommodate source-specific CSV formats, archive source files and produce Parquet datasets with lineage metadata: \`source_file\`, \`source_row\` and \`ingested_at\`.

\### Silver — transformation and harmonization

\| Notebook | Main transformations |
\| --- | --- |
\| \`silver_finland.ipynb\` | Standardizes demographics and aggregates monthly unemployment observations into quarterly rates. |
\| \`silver_sweden.ipynb\` | Standardizes categories and dates, forward-fills missing monthly rates within demographic groups and aggregates to quarters. |
\| \`silver_switzerland.ipynb\` | Translates demographic labels, harmonizes quarterly observations and aligns them with the expected demographic grid. |
\| \`silver_eurostat.ipynb\` | Harmonizes economic and education datasets, incorporates supplementary Swiss GDP, separates rejected and duplicate records, aggregates monthly inflation to quarters and prepares annual education data. |

The common unemployment grain is one row per country, quarter, gender and age group. Rates are represented as decimals. Missing observations should be distinguished from zero unemployment.

Eurostat additionally produces quality-control Parquet files for rejected records, duplicates and quality counts. Validation is performed using notebook-specific checks, including key uniqueness, value ranges, schema checks and saved-file row counts where implemented.

\### Gold — analytical tables

The Gold layer produces four Parquet files in \`ETL/data/gold/\`.

\| Table | Notebook | Grain / content |
\| --- | --- | --- |
\| \`DimDate.parquet\` | \`gold_dimdate.ipynb\` | One row per quarter; \`year_quarter\`, \`year\`, \`quarter\` (67 quarters). |
\| \`FactUnemployment.parquet\` | \`gold_unemployment.ipynb\` | Country, quarter, gender and age group; unemployment rate. The expected grid contains 1,809 combinations. |
\| \`FactEducation.parquet\` | \`gold_facteducation.ipynb\` | Country, year, gender and age group; separate bachelor and master degree measures. |
\| \`FactMacroeconomics.parquet\` | \`gold_gdp_inflation.ipynb\` | Country and quarter; GDP and inflation measures. |

Unemployment and macroeconomic facts share the \`country\` and \`year_quarter\` fields. Education is annual and must be compared at the appropriate time grain to avoid double counting. GDP values should not be assumed to share a common currency or unit without checking the source definitions.

\### SQL and reporting

\`to_sql.ipynb\` is included as the final step of the default orchestration sequence. Configure the database connection and any additional dependencies required by that notebook before executing it. Power BI is the downstream reporting target; report completion and database connectivity are not verified here.

\## Technology stack

\| Technology | Role |
\| --- | --- |
\| Python / pandas | Data ingestion, cleaning, transformation and aggregation |
\| Apache Parquet / PyArrow | Columnar data storage |
\| Jupyter Notebook | Modular ETL development |
\| nbformat / nbclient | Sequential notebook orchestration |
\| pathlib / shutil | File management and source archiving |
\| JSON Lines | Append-only execution logging |
\| SQL / Power BI | Downstream storage and reporting |
\| Git / GitHub | Version control and collaboration |

\## Repository structure

Key files and directories:

\`\`\`text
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
\`\`\`

\## Getting started

Use Python 3.12 or newer (the notebooks include Python 3.12-style f-strings). From the repository root, install the core notebook and Parquet dependencies:

\`\`\`bash
python -m pip install pandas pyarrow jupyter nbformat nbclient
cd ETL
jupyter notebook
\`\`\`

Open \`run_pipeline.ipynb\` and run all cells. Ensure the source CSV files are available and the selected Jupyter kernel has the dependencies installed. For a full run including SQL, configure \`to_sql.ipynb\` first.

\### Pipeline parameters

The first cell of \`run_pipeline.ipynb\` defines:

\`\`\`python
bronze_stages = None
silver_stages = None
gold_stages = None
pipeline_root = None
kernel_name = "python3"
\`\`\`

\`None\` selects every notebook in the corresponding layer. By default, the pipeline root is the current working directory, which should be \`ETL/\`. For scheduled execution, provide the absolute path to that directory and ensure it is on the Python import path.

The default execution order is Bronze → Silver → Gold → SQL. Each child notebook runs in a fresh kernel with a 60-second timeout per cell. The runner stops on an exception, records the failure and displays the log in a \`finally\` block.

To run only a consecutive subset of a layer, provide its notebook filenames in their default order. For example, to omit SQL while running all Gold transformations:

\`\`\`python
gold_stages = [
&#x20;   "gold_dimdate.ipynb",
&#x20;   "gold_facteducation.ipynb",
&#x20;   "gold_gdp_inflation.ipynb",
&#x20;   "gold_unemployment.ipynb",
]
\`\`\`

The main runner still executes the other layers. To rerun just one notebook, open it directly or call the relevant runner function after loading its definition. Ensure all prerequisite input files already exist.

\## Logging and monitoring

Execution events are appended to \`ETL/logs/runs.jsonl\` using the shared \`support/pipeline_support.py\` module. The orchestrator records notebook starts and failures; individual notebooks record successful outputs and dataset-specific warnings or failures.

\| Field | Meaning |
\| --- | --- |
\| \`timestamp\` | UTC event time in the updated logging helper |
\| \`stage\` | \`bronze\`, \`silver\` or \`gold\` (including SQL in the current runner) |
\| \`notebook\` | Notebook filename |
\| \`status\` | \`started\`, \`success\`, \`failed\` or \`warning\` |
\| \`file_count\` | Input files processed, where recorded |
\| \`row_count\` | Output rows written, where recorded |
\| \`reason\` | Failure or warning explanation |
\| Additional metrics | Accepted, rejected, duplicate or missing records, where applicable |

Example event (illustrative):

\`\`\`json
{"timestamp":"2026-12-17T09:00:00+00:00","stage":"gold","notebook":"gold_dimdate.ipynb","status":"success","file_count":0,"row_count":67}
\`\`\`

From a notebook running in \`ETL/\`, inspect the execution history using the updated logging helper:

\`\`\`python
from pathlib import Path
from support.pipeline_support import display_log

WORK = Path.cwd()
display_log(WORK)
display_log(WORK, stage="silver")
display_log(WORK, status="failed")
\`\`\`

Historical events may retain older field names. A failure can be recorded by both the child notebook and the orchestrator. Logs are execution history, not a guarantee of data completeness.

\## Project status

\| Component | Status |
\| --- | --- |
\| Bronze ingestion — four source groups | Implemented |
\| Silver transformations — all four notebooks | Implemented |
\| Cross-country unemployment harmonization | Implemented |
\| Gold dimension and three fact tables | Implemented |
\| End-to-end notebook orchestration | Implemented |
\| Standardized JSONL logging | Implemented in updated notebooks |
\| SQL loading | Included in orchestration; environment-dependent |
\| Power BI reporting | Completed |

The project demonstrates reproducible ingestion, source traceability, layered storage, cross-country data harmonization, analytical modeling, data quality validation, execution monitoring and collaborative version control.

## Final Project Delivery

As of 17 December 2026, the European Labour Market & Economic Indicators ETL mini-project is complete. The project covers the full data engineering lifecycle, from source data ingestion and transformation to analytical storage, business intelligence reporting and final presentation.

### SQL implementation and validation

The SQL layer provides structured storage for the analytical tables generated by the Gold layer.

The database implementation includes primary keys, composite primary keys and foreign key relationships to enforce data integrity and maintain the defined analytical grain of each table.

The following SQL resources are available in the repository:

| File | Purpose |
| --- | --- |
| [create_tables.sql](sql/create_tables.sql) | Creates the dimension and fact tables, including primary and foreign key constraints. |
| [clear_data.sql](sql/clear_data.sql) | Clears existing data in preparation for reloading. |
| [sql_queries.ipynb](sql/sql_queries.ipynb) | Contains SQL queries for data exploration and validation. |
| [to_sql.ipynb](ETL/to_sql.ipynb) | Loads the Gold-layer analytical data into the SQL database. |

Database connections and execution remain environment-dependent and require appropriate local configuration.

### Power BI reporting

The Power BI reporting layer has been completed, providing an analytical interface for exploring European labour market and economic indicators across Finland, Sweden and Switzerland.

The reporting solution builds upon the harmonized datasets produced by the ETL pipeline and provides a foundation for answering analytical questions such as:

- How have unemployment rates changed over time across the three countries?
- How does unemployment differ between age groups?
- What differences can be observed between genders?
- How do youth unemployment rates compare across countries?
- How do education levels differ across demographic groups?
- How have GDP and inflation developed over time?
- What relationships can be observed between unemployment and macroeconomic indicators?

These comparisons are intended for exploratory analysis and do not establish causal relationships.

The completed Power BI report can be accessed here:

[European Labour Market Report (.pbix)](powerbi/European%20Labour%20Market%20Report.pbix)

### Power BI data model

The analytical data model brings together unemployment, education and macroeconomic data while respecting the different levels of granularity.

Quarterly and annual observations are treated separately where necessary to support accurate aggregation and meaningful comparisons.

![Power BI Data Model](powerbi/powerbimodel.png)

### Opening the Power BI report

1. Download the Power BI report from the `powerbi/` directory.
2. Open the `.pbix` file in Microsoft Power BI Desktop.
3. Review the report pages and data model.
4. Configure the database connection and credentials if a data refresh is required.

### Final presentation

The final project presentation has been completed and is available in the `presentation/` directory.

[Download the final project presentation (.pptx)](presentation/ETL%20Mini%20Project%20-%20European%20Labour%20Market.pptx)

### Final deliverables and completion status

The following table supersedes the earlier provisional project status.

| Component | Final status |
| --- | --- |
| Source data collection | Completed |
| Bronze ingestion | Completed |
| Silver cleaning and harmonization | Completed |
| Gold analytical modeling | Completed |
| Data quality validation | Completed |
| Pipeline orchestration | Completed |
| Execution logging and monitoring | Completed |
| SQL implementation and loading | Completed |
| SQL validation | Completed |
| Power BI data model | Completed |
| Power BI reporting | Completed |
| Final project presentation | Completed |
| GitHub repository documentation | Completed |

### Limitations and analytical considerations

Although the project is complete, several considerations remain relevant when interpreting the analytical results:

- National unemployment definitions and collection methodologies may differ.
- Missing observations should not automatically be interpreted as zero.
- Forward-filled observations represent estimated values rather than newly reported measurements.
- Annual education data and quarterly economic data require careful handling when combined.
- GDP units and currencies must be considered when making cross-country comparisons.
- Observed correlations between economic indicators do not necessarily imply causation.

### Conclusion

The completed project demonstrates an end-to-end data engineering and business intelligence workflow, combining heterogeneous European statistical datasets into a structured and reproducible analytical solution.

By implementing a Bronze, Silver and Gold architecture, SQL integration, data validation, execution monitoring and Power BI reporting, the project transforms raw statistical data into accessible information that supports cross-country labour market and economic analysis.

The project also demonstrates practical experience in collaborative development, version control, dimensional modeling, data quality management and communicating analytical results through business intelligence tools.
