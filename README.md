# IEOR 162 – Course Project (Fall 2026): Llamazon

Order selection and delivery routing for Llamazon, modeled as Mixed-Integer Linear Programs in AMPL.
The assignment is in [`162_F2026_Project.pdf`](162_F2026_Project.pdf). Due **Friday, December 4, 2026, 11:59 pm**.

## Results at a glance

| Task | What it solves | Result |
|---|---|---|
| 1. Order selection | Knapsack: budget $180, truck 27 kg, no routing | Orders 7, 11, 12, 15 – profit **$427** (before transport) |
| 2. Delivery routing | TSP on the Task 1 orders | Route 0→7→15→12→11→0, 86 km – profit **$169** |
| 3. Joint selection + routing | Prize-collecting TSP, one truck | Orders 1, 2, 3, 4, 6, 7, 10, 42 km – profit **$275** |
| 4. Multiple vehicles | Prize-collecting VRP, 5 vehicles, budget $450 | Vehicles 1, 2, 3, 13 orders, 146 km – profit **$381** |
| 5. Sensitivity analysis | Task 4 model under 3 scenarios | (a) revenue +20%: **$657** · (b) $3.90/km: **$255.80** · (c) vehicles 1–2 only: **$353** |

All results are proven optimal by HiGHS and were also verified independently by exhaustive enumeration.
Optimal **routes are not unique** (any route can be driven in reverse, and some vehicles have other equally short sequences):
if your run shows a different sequence with the same km and profit, it is equally correct.

## Repository structure

```
data/                     shared data (Tables 1–3 of the assignment)
  orders.dat                revenue, preparation cost, weight of each order
  distances.dat             distance matrix (node 0 = warehouse)
  vehicles.dat              capacity and activation cost of each vehicle
task1/ … task4/
  taskN.mod                 AMPL model
  taskN.run                 AMPL run file (solves and prints the report)
  taskN_colab.ipynb         self-contained notebook to run the task on Google Colab
  taskN_formulation.pdf     MILP formulation, explanation and optimal solution (LaTeX source: .tex)
task4/task4_report.run      report printed by Task 4, reused by Task 5
task5/
  task5.run                 re-solves the Task 4 model for the baseline and the 3 scenarios
  task5_save.run            helper that stores each scenario's results for the comparison table
  task5_colab.ipynb         notebook for Colab
  task5_sensitivity.pdf     scenarios, results and interpretation (LaTeX source: .tex)
```

Subtours are eliminated in Tasks 2–5 with a **single-commodity flow** formulation (one flow per vehicle in Tasks 4–5), as suggested in the assignment.

## How to run

### On Google Colab (easiest)
1. Open `taskN/taskN_colab.ipynb` in Colab (File → Upload notebook), or in VS Code with the Google Colab extension.
2. In the second code cell, replace `PASTE-YOUR-UUID-HERE` with your AMPL license UUID.
3. Run all cells.

The notebooks recreate the data and model files on the Colab machine with `%%writefile`, so nothing else needs to be uploaded.

**License:** Tasks 1–3 run with the AMPL demo, but **Tasks 4 and 5 need a license** (the model has ~2,400 variables, the demo limit is 2,000).
Get a free Community Edition license at <https://ampl.com/ce>; the UUID is on <https://portal.ampl.com>.
After pasting it, restart the Colab session before running.

### With a local AMPL installation
Run each file from inside its folder (the paths to `../data` are relative):

```
cd task1
ampl task1.run
```

Task 5 must be run from `task5/` and needs the `task4/` folder next to it.

### Solver
All run files use `option solver highs;`. Task 4 and Task 5 take from a few seconds to a few minutes.
If they are too slow, change it to `option solver gurobi;` (included in the Community Edition).

## Notes
- Printed values use `%.0f`/`%g` rather than `%d`: AMPL's `%d` truncates solver values such as 0.9999999, which can print 41 km instead of 42.
- The `.tex` files compile with `pdflatex` (packages: `lmodern`, `booktabs`, `tikz`, `fancyhdr`), using the same Computer Modern font as the assignment.
