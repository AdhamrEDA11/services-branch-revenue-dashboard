# Review

A review of the report as a reader meets it, in the order the defects are visible on the page. Each
point names what is wrong, what the evidence is, and what fixes it. Nothing here is a matter of
taste: every item can be checked against `images/01-dashboard.png`.

## 1. The percentage card reads 100.00 when nothing is selected

**Severity: high, because it is the first thing a visitor sees.**

The card in the top right is labelled `revenue% of overall by region` and shows `100.00`. With no
region selected, the selected region is all four regions, so the region's revenue and the overall
revenue are the same number and the share is 100 percent. The card is technically right and
practically useless: it reports nothing until someone clicks a region, and nothing on the page says
so.

**Fix:** show the share only when one region is selected, or replace the card with something that
reads at rest, such as revenue per hour or the count of service rows. If the card stays, its title
should say "select a region" when the filter is empty.

## 2. The five departments are within one percent of each other

**Severity: medium, because the visual carries no signal.**

The department bar chart reads Audit 39.2241M, Management 39.2214M, Advisory 39.0243M, Tax 38.9910M,
Legal 38.8590M. The spread between the largest and the smallest is 0.3651M on 39M, under one percent.
A reader spends a visual slot and learns that departments are flat, which is a real finding once, and
then it is the same finding on every refresh.

**Fix:** keep it, but state the flatness in the title ("five departments within 1% of each other")
and spend the freed space on a cut that varies, such as revenue per hour by department, or the
department mix by region.

## 3. The month slicer is out of order and shows six months at a time

**Severity: medium, it makes a filter harder to use than it needs to be.**

The buttons read Apr, Feb, Aug, Jan, Dec, Jul, in two columns, with a paging arrow to reach the rest.
The order is neither chronological nor alphabetical, so a reader looking for September hunts. The
cause is not established from the artifacts: no sort-by column is visible on the date table in the
model view, and the view does not show how the column itself is set up.

**Fix:** sort `Month` by a month number column, and size the slicer so all twelve months fit.

## 4. The line chart promises year and quarter levels the data cannot use

**Severity: low to medium, it is a title problem rather than a chart problem.**

The title reads "total revenue by Year, Quarter and Month" and the visual carries the year, quarter,
month and day levels of the date hierarchy. The data covers a single year, 2023, and the axis runs
from January to December of that year. The year and quarter levels therefore drill into one year and
four quarters, which adds nothing a reader cannot see already.

Two smaller things sit in the same corner: the axis title under the chart reads "Year" while the axis carries months, and the vertical axis title is cut to "total revenue (Millo…".

**Fix:** retitle to "revenue by month, 2023", drop the year and quarter levels from the visual, and rename the axis titles to "month" and "revenue (millions)".

## 5. Client names are truncated in the table

**Severity: low, cosmetic but visible.**

The table shows "Abbott, Turner and B", "Acosta, Lewis and Pr" and "Adams, Clark and Mil". The names
are cut by the column width, not by the data. The same rows also appear in no obvious order: 20,700,
13,800, 58,500, 46,800, 57,000, 75,300, 40,500.

**Fix:** widen the column, and sort by revenue descending so the table answers "who are the biggest
clients" instead of listing an arbitrary seven.

## 6. `service_id` is set to sum

**Severity: low, model hygiene.**

The model view shows `service_id` with a sigma, so Power BI will sum the key if it is ever dropped
into a visual. A summed identifier is meaningless, and a reader who sees it would be right to
distrust the rest of the page.

**Fix:** set the summarisation to "Don't summarize" on `service_id` and on `service_type_id`.

## Smaller points, same review

- **The region slicer and the region donut repeat the same field.** The slicer filters by
  `Branch_data.Region` and the donut breaks down by the same column, so half the page is one column
  twice.
- **`total_revenue` is stored, not computed.** It is `hours` multiplied by `hourly_rate` on every row
  in the sample, held as its own column. Any correction to hours or rate has to be applied to the
  revenue column too, or the two drift apart. A calculated column would remove the risk.
- **`service_type_id` has no lookup table.** The code appears in the data and nowhere in the model, so
  nothing on the page can say what a type of 6 means.
- **No client table.** `client_name` is repeated on every service row rather than held once in a
  client dimension, which is what makes the client table on the page a long scrolling list instead of
  a clean ranking.

## What the report does well

Worth saying, because the review above is long: the two-table model is the right shape for this
data, both relationships are correct and single-directional, Branch_data into Services_data on
branch_id and Table Date into Services_data on service_date, so a filter on either lookup
reaches the fact table and nothing filters back, a calculated date table drives the month and
quarter slicers rather than date columns being cut in DAX, though it is built from the fact
dates rather than a fixed calendar and is not marked as a date table, the revenue column is
stored consistently across every row visible in the sample, and the page answers four different
questions (how much, who, where, when) without a second tab. For a one-page report over two
tables, the foundation is sound. The defects are presentation and model hygiene, not structure.
