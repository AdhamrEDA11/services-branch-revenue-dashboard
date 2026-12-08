# Data dictionary

Two tables, one date table, three measures. Everything below is read from the report's model view
(`images/05-powerbi-model.png`), the SQL Server diagram (`images/04-sql-server-diagram.png`) and the
query results in `images/02-branch-table.png` and `images/03-service-rows.png`.

**Two things to keep in mind while reading this.**

1. The report file stores its model in a compressed binary, so column **types are reconstructed** from
   the values shown, not read from the file. Where a type is a judgement, it says so.
2. There is **no source data file** for this project. Row counts, ranges and totals in this dictionary
   come from the report and the ten rows the query returned, not from a file that could be counted.

## Branch_data

Four rows, one per branch. This is the table the region slicer and the region donut read.

| Column | Type (reconstructed) | Key | What it holds | Values shown |
| --- | --- | --- | --- | --- |
| `Branch_ID` | char(2) | Primary key | Short branch code, referenced by `Services_data.branch_id` | `AM`, `AP`, `EA`, `EM` |
| `Country` | nvarchar | | The country the branch sits in | United States, China, Nigeria, United Kingdom |
| `Region` | nvarchar | | Sales region the branch reports into | Americas, Apac, Emea, Europe |

The four rows as the query returns them:

| Branch_ID | Country | Region |
| --- | --- | --- |
| AM | United States | Americas |
| AP | China | Apac |
| EA | Nigeria | Emea |
| EM | United Kingdom | Europe |

One branch per country, and one country per region, so region and branch are effectively the same
level of detail here: filtering by region and filtering by branch give the same rows.

## Services_data

One row per service delivered and billed.

| Column | Type (reconstructed) | Key | What it holds | Values shown |
| --- | --- | --- | --- | --- |
| `service_id` | int | Primary key | Row identifier for the service | 1 to 10 in the sample |
| `service_type_id` | int | | Code for the type of service | 1, 4, 5, 6, 8, 9 |
| `client_name` | nvarchar | | Client the service was billed to | Dunn-Joseph, Grimes LLC, Harris PLC, Ibarra Ltd, Ramirez Ltd, Ferrell-Johnston, Wells and Sons, Jackson Group, and truncated longer names |
| `hours` | int | | Hours billed on this row | 1, 2, 4, 5, 7, 8, 10 |
| `service_date` | date | | Date the service was delivered | All ten sample rows fall in 2023 |
| `service_time` | time | | Time of day the service was recorded | 03:46:30 to 20:06:26, stored to seven fractional digits |
| `hourly_rate` | decimal | | Rate charged per hour on this row | 600, 900, 1200, 1500 |
| `total_revenue` | decimal | | Revenue on this row | 1,200 to 12,000 in the sample |
| `branch_id` | char(2) | Foreign key to `Branch_data.Branch_ID` | Branch that delivered the service | AM, AP, EA, EM |
| `department` | nvarchar | | Department that delivered the service | Audit, Management, Advisory, Tax, Legal |
| `service_description` | nvarchar | | What the service was | Strategy Consulting, Legal Consultation, Annual Tax Filing, Quarterly Review, Market Analysis |

### What the ten sample rows show

The ten rows returned by the query, in order:

| service_id | service_type_id | client_name | hours | service_date | hourly_rate | total_revenue | branch_id | department | service_description |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | 6 | Dunn-Joseph | 10 | 2023-06-07 | 1,200 | 12,000 | EM | Tax | Strategy Consulting |
| 2 | 6 | Grimes LLC | 4 | 2023-08-25 | 900 | 3,600 | EA | Legal | Legal Consultation |
| 3 | 5 | Ramirez, Rodriguez a | 7 | 2023-03-04 | 900 | 6,300 | AP | Audit | Annual Tax Filing |
| 4 | 4 | Vaughn, Wall and Woo | 1 | 2023-12-11 | 1,200 | 1,200 | AP | Tax | Annual Tax Filing |
| 5 | 5 | Harris PLC | 2 | 2023-08-20 | 600 | 1,200 | AM | Management | Quarterly Review |
| 6 | 8 | Ibarra Ltd | 5 | 2023-12-24 | 1,500 | 7,500 | AM | Management | Quarterly Review |
| 7 | 6 | Ramirez Ltd | 8 | 2023-10-18 | 1,200 | 9,600 | EM | Advisory | Market Analysis |
| 8 | 1 | Ferrell-Johnston | 2 | 2023-04-28 | 1,500 | 3,000 | EM | Management | Legal Consultation |
| 9 | 1 | Wells and Sons | 7 | 2023-11-04 | 1,200 | 8,400 | AP | Management | Legal Consultation |
| 10 | 9 | Jackson Group | 5 | 2023-01-19 | 1,500 | 7,500 | EM | Tax | Legal Consultation |

On all ten rows, `total_revenue` is exactly `hours` multiplied by `hourly_rate`. So the revenue
column is a stored product rather than an independent figure, and it is the column the report sums.

Two smaller observations from the same ten rows:

- `service_type_id` has no lookup table in the model, so nothing in the report explains what a type
  code of 6 or 9 means.
- Some client names are long enough to be cut by the grid's column width in SQL Server (the
  "Ramirez, Rodriguez a" row), and some are cut in the Power BI table. Neither is a data error, but
  neither is readable at a glance either.

## Table Date

A separate date table, marked as a date table in the model, with four columns:

| Column | Type (reconstructed) | What it holds |
| --- | --- | --- |
| `Date` | date | One row per calendar date, the column the relationship uses |
| `Month` | text | Month name, used by the month slicer |
| `quarter` | text | Qtr1 to Qtr4, used by the quarter slicer |
| `year` | int | Calendar year |

The rows are not visible in any screenshot, so this dictionary cannot say what date range the table
covers or how it is built (calculated table, DAX, or loaded). The month slicer's ordering runs Apr,
Feb, Aug, Jan, Dec, Jul, which is neither chronological nor alphabetical; nothing in the artifacts
establishes why. No sort-by column is visible in the model view, which is where the fix belongs.

## Relationships

| From | To | Cardinality | Direction |
| --- | --- | --- | --- |
| `Branch_data[Branch_ID]` | `Services_data[branch_id]` | One to many | Single, branch filters services |
| `Table Date[Date]` | `Services_data[service_date]` | One to many | Single, date filters services |

Both are shown in `images/04-sql-server-diagram.png` (the SQL Server side) and
`images/05-powerbi-model.png` (the Power BI side). There is no relationship between the date table
and the branch table, so a date filter reaches region through the service rows.

## Measures

Three measures, all in a table called `all measure`, with the names the model view shows. The
expressions below are a **reconstruction**: the report file stores its DAX in the same compressed
binary as the data, so the original text cannot be read out of it. These expressions are written to
reproduce what the page displays, and nothing here is presented as his original formula.

```dax
total revenue = SUM ( Services_data[total_revenue] )

total hours = SUM ( Services_data[hours] )

revenue% of overall by region =
VAR RegionRevenue = [total revenue]
VAR OverallRevenue =
    CALCULATE ( [total revenue], REMOVEFILTERS ( Branch_data[Region] ) )
RETURN
    DIVIDE ( RegionRevenue, OverallRevenue )
```

What each one does, as the page demonstrates it:

- **total revenue** sums the stored revenue column and drives the revenue card, the department bar,
  the region donut, the line chart and the client table. The card shows it as `195.32M`, so a custom
  format string is applied for display; the table shows the same figure as `195,319,800.00`.
- **total hours** sums the hours column. The card shows `217K`, again a display format rather than a
  rounded value in the model.
- **revenue% of overall by region** is a share of the grand total, which is why the card reads
  `100.00` until a region is selected. With no filter on `Branch_data[Region]`, the numerator and
  the denominator are the same number.

Because the measure removes only the region filter, a quarter or month filter would leave it reading
100.00 too: it answers "how much of all revenue does the selected region carry", and nothing else.
That is a narrow question for a card that sits in the most prominent row on the page.
