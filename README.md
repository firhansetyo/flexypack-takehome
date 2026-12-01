# FlexyPack Take-Home: Strategy & Operations Analyst

**Candidate:** Firhan Setyo Pambudi
**Submitted:** 01/12/2026

> The dataset is confidential and is NOT included in this repository.

## Time spent

Approximately **10 hours** in total.

| Date | Start | End | Hours | What I did |
|---|---|---|---|---|
| 27 Nov 2026 | 10:00 | 11:30 | 1.5 | Environment setup: installed Docker Desktop and WSL, started the database with docker compose, fixed connection issues |
| 28 Nov 2026 | 13:00 | 14:15 | 1.25 | Connected VS Code (SQLTools), verified the 7 tables, ran audit queries A and B (order status, time range) |
| 29 Nov 2026 | 19:00 | 20:00 | 1.0 | Audit queries C to E (duplicates, orphans, header vs lines); recorded findings in data_decisions.md |
| 30 Nov 2026 | [13:45] | [14:30] | [0.75] | Finished audit (currency, tax, units, price vs list and cost); below-cost drill-down; built analytics.v_sales_lines and verified it against the audited totals |
| 30 Nov 2026 | [14:30] | [18.30] | [4.0] | Built the per-salesperson scorecard view and analyzed the results |
| 01 Dec 2026 | [06:00] | [07.30] | [1.5] | Completed L1–L3 drill-down analysis, developed recommendations, and prepared the memo and submission files |

## Use of generative AI

- **Tool:** Claude (Anthropic), ChatGPT (OpenAI)
- **Used for:** Environment setup help (Docker Desktop / WSL installation, connecting to the database); a checklist of data-quality checks; [add: SQL review, memo wording, etc.]
- **Data shared with the tool:** the take-home zip was uploaded to request project setup and technical guidance. For the initial review, the inspection was limited to the project file structure, README, database schema, data-loading scripts, and CSV headers and row counts. The raw CSV data rows were not intentionally inspected or analyzed directly through the chat. In subsequent discussions, I shared SQL outputs and aggregated analytical findings, including grouped customer and salesperson performance results, rather than pasting raw transaction-level records or individual customer details.
- **What I verified myself:** Ran the audit and analysis SQL queries against the local PostgreSQL database, reviewed the data-quality results, and checked the analytical views against the source totals. I also reviewed the below-cost transactions, salesperson performance, and L1–L3 drill-down results. I checked the key calculations, assumptions, and figures used in the final memo against the query outputs.
- **Decisions and conclusions:** Reviewed and finalized the metric definitions, data-handling decisions, analytical interpretations, and business recommendations presented in this submission. Generative AI tools were used as supporting tools for SQL troubleshooting, analytical review, and documentation. However, I take responsibility for the final decisions and conclusions and can explain the reasoning, assumptions, limitations, and business implications behind them.

## How to run

1. Start the database from the provided folder (`takehome_pg`): `docker compose up -d`
   Connection: `localhost:5433`, database `takehome`, user and password `analyst`.
2. Run the SQL files in `sql/` in order: `01_audit.sql`, then [`02_...`, `03_...`].

## Deliverables

- `memo/`: business memo for the sales director
- `sql/`: audit, analytical views, and drill-down SQL scripts
- `data_decisions.md` : data-quality findings, metric decisions, assumptions, and their impact on reported figures

The analysis and reported metrics are reproducible using the provided SQL scripts against the locally supplied assessment database.

The raw dataset and any row-level personal or confidential information are not included.