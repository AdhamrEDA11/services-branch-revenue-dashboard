[![The cover of the Services Branch Analysis & Design document](images/00-analysis-and-design.png)](docs/analysis-and-design.pdf)

**[Read the Analysis & Design document (PDF)](docs/analysis-and-design.pdf)** · 28 pages, with the analysis, the model and its two relationships, the page visual by visual, and how each figure was validated

# Services revenue dashboard

A services business bills hours against four regional branches. This project puts those service records into a SQL Server database, models them in Power BI, and reports revenue on a single page: four cards and charts that answer who buys, which region earns, which department earns, and how the money moves through the year.

[![The cover of the Services revenue dashboard case study](images/00-cover.png)](docs/case-study.pdf)

**[Read the case study (PDF)](docs/case-study.pdf)** · 8 pages, with the model, the numbers and the review

![The one-page report: four cards and four charts over 217K billed hours.](images/01-dashboard.png)

*The one-page report: four cards and four charts over 217K billed hours.*

**Dashboard PDF:** [`dashboard/Services-Branch-Dashboard.pdf`](dashboard/Services-Branch-Dashboard.pdf) · Static PDF of the 1-page Power BI report, exported 11 December 2026.


**The question.** Who buys, which region earns, which department earns, and how does the money move through the year?

**What it found.**
- Total revenue is 195.32M across 217K billed hours, and Europe is 37.73% of it while the other three regions sit between 12.34% and 24.97%.
- The five departments sit inside one percent of each other, so the department chart says flat and nothing more.

**Running it.** The SQL Server scripts are in `sql/` and run in order; the Power BI file is not published here, and the page is documented visual by visual in the README.

## At a glance

| | |
| --- | --- |
| **Revenue** | 195,319,800.00, shown on the page as 195.32M |
| **Billed hours** | 217K |
| **Branches** | 4: Americas, Emea, Apac, Europe |
| **Departments** | 5, from Audit to Legal |
| **Model** | 2 tables and a date table, two relationships |
| **Report** | 1 page, 10 visuals, 3 measures |

## What is in this repository

| Path | What it is |
| --- | --- |
| `images/00-analysis-and-design.png` | The cover of the Analysis & Design document |
| `docs/analysis-and-design.pdf` | The Analysis & Design document, 28 pages |
| `images/00-cover.png` | The cover of the case study |
| `docs/case-study.pdf` | Eight-page case study: the model, the page, the numbers, the review |
| `docs/data-dictionary.md` | Every column in both tables, what it holds, and the three measures |
| `docs/review.md` | The review of the report: what it shows well and what it gets wrong |
| `sql/schema.sql` | Recreates the two tables and the relationship, reconstructed from the report's model view |
| `images/01-dashboard.png` | The report page, unfiltered |
| `images/02-branch-table.png` | The four branch rows, as returned by a query in SQL Server |
| `images/03-service-rows.png` | Ten service rows, the columns the model is built from |
| `images/04-sql-server-diagram.png` | The two tables and their relationship in SQL Server |
| `images/05-powerbi-model.png` | The model as Power BI sees it, including the date table and the measures |

## The question

The report is one page and the model is two tables. That is the whole project, and this repository documents it in full rather than dressing it up: the schema, the report page visual by visual, the numbers the page displays, and the six things the page still gets wrong.

## How it is built

### The model

Two tables, two relationships, one date table.

`Branch_data` holds the four branches. `Branch_ID` is the key, two characters: `AM` United States Americas, `AP` China Apac, `EA` Nigeria Emea, `EM` United Kingdom Europe.

`Services_data` holds one row per service delivered: the client, the hours billed, the hourly rate, the revenue on that row, the date and time, the department that delivered it, and the branch it belongs to. `branch_id` points at `Branch_data`.

The relationship is one branch to many services, `Branch_data[Branch_ID]` to `Services_data[branch_id]`, single direction. A separate `Table Date` table supplies `Date`, `Month`, `quarter` and `year` and relates to `Services_data.service_date`, which is what the quarter and month slicers read.

The full column list, with types and what each column holds, is in [`docs/data-dictionary.md`](docs/data-dictionary.md).

### The report

One page, ten visuals, three measures.

![The Services revenue dashboard](images/01-dashboard.png)

| Visual | Fields | What it shows |
| --- | --- | --- |
| Slicer | `Branch_data.Region` | The four regions as buttons: Americas, Emea, Apac, Europe |
| Slicer | `Table Date.quarter` | Qtr1 to Qtr4 |
| Slicer | `Table Date.Month` | Month buttons, six visible at a time, paged |
| Card | `total revenue` | 195.32M |
| Card | `total hours` | 217K |
| Card | `revenue% of overall by region` | 100.00 with nothing selected |
| Table | `client_name`, `total revenue` | Clients and what each one billed, with a total row |
| Bar chart | `Services_data.department`, `total revenue` | Five departments, Audit to Legal |
| Donut | `Branch_data.Region`, `total revenue` | Revenue split across the four regions |
| Line chart | `Table Date` year, quarter, month, `total revenue` | Revenue month by month through 2023 |

## What the numbers show

Unfiltered, the page reads:

- Total revenue **195,319,800.00**, shown on the card as 195.32M, across **217K** billed hours.
- **Europe** 73.69M (37.73%), **Apac** 48.76M (24.96%), **Americas** 48.77M (24.97%),
  **Emea** 24.1M (12.34%). Rounded to two decimals the four shares add to 100.00; on the donut
  the Apac label is cut off by its own width and reads 24.9..., so a reader who adds the labels
  exactly as printed gets 99.94. That shortfall comes from the cut label, not from the data.
- **Audit** 39.2241M, **Management** 39.2214M, **Advisory** 39.0243M, **Tax** 38.9910M,
  **Legal** 38.8590M.
- Monthly revenue between **14.9M and 17.2M** across the twelve months of 2023.

Two things follow from those numbers and are worth saying plainly. The five departments sit inside one percent of each other, so the department chart says "flat" and nothing more. And the revenue is spread so widely across clients that the seven client rows visible in the table sum to 312,600 against a total row of 195,319,800, because the table scrolls through a much longer client list than it shows.

## Reproducing it

`sql/schema.sql` creates the `ServicesBranch` database, both tables, the primary keys, the foreign key and the date table, in the shape the model view shows. It creates structure only: the rows live in the report file, so the tables come up empty and the report has nothing to read until data is loaded.

```sql
-- SQL Server
sqlcmd -S localhost -i sql/schema.sql
```

## Limitations

Six defects in the page, documented in full in [`docs/review.md`](docs/review.md):

1. The percentage card reads **100.00** when nothing is selected, which is what every visitor sees
   first. It only means something after a region is clicked.
2. The five departments are within 1% of each other, 39.2241M down to 38.8590M, so the department
   chart carries almost no signal.
3. The month slicer is out of order: Apr, Feb, Aug, Jan, Dec, Jul. Six of twelve months show at a
   time and the order is not chronological.
4. The line chart is titled "total revenue by Year, Quarter and Month", but the data is a single
   year, so the year and quarter levels do nothing.
5. Client names are truncated in the table: "Abbott, Turner and B", "Acosta, Lewis and Pr",
   "Adams, Clark and Mil".
6. `service_id` is set to sum in the model, which it should not be. Summing a key is meaningless
   and it invites a wrong total if the column is ever used in a visual.

What is not here:

- **No `.pbix`.** The Power BI file is not in this repository. This repository is the written record:
  schema, dictionary, case study, screenshots.
- **No source data.** The service rows and branch rows are not in the repository, and no source file
  exists to check the report against. Every number in this repository is what the report displays.
- **No original SQL script.** `sql/schema.sql` is a reconstruction written from the model view and
  the query results in `images/`, not the script that created the database.
- **No Python.** The report was built with SQL Server, Power BI and DAX. Nothing in the project's
  artifacts shows Python work, so none is claimed here.

## Where the numbers come from

Every figure in this repository is read off the report page and the query results in `images/`, and the case study says so on each page that carries a number. Nothing is recomputed, because there is no source file to recompute from. Where arithmetic on displayed values is used, it is labelled as arithmetic on displayed values.

---

Adham Reda · data analyst · SQL Server, Power BI, DAX

---

Code in this repository is [MIT licensed](LICENSE). The written documents and images are © 2026 Adham Reda.
