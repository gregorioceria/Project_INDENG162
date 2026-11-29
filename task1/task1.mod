# ============================================================
#  TASK 1 - Order Selection (knapsack with two constraints)
#  Only Josephine's truck, no routing / transportation costs.
# ============================================================

# ---------- Sets ----------
set ORDERS;                          # customer orders i = 1..15

# ---------- Parameters ----------
param product {ORDERS} symbolic;     # product name (for reporting only)
param r {ORDERS} >= 0;               # revenue of order i ($)
param c {ORDERS} >= 0;               # preparation cost of order i ($)
param w {ORDERS} >= 0;               # weight of order i (kg)
param B >= 0;                        # preparation budget ($)
param Q >= 0;                        # capacity of Josephine's truck (kg)

# ---------- Decision variables ----------
var x {ORDERS} binary;               # x[i] = 1 if order i is accepted

# ---------- Objective ----------
# Profit = revenue - preparation cost of the accepted orders
maximize Total_Profit:
    sum {i in ORDERS} (r[i] - c[i]) * x[i];

# ---------- Constraints ----------
# Total preparation cost cannot exceed the budget
subject to Budget:
    sum {i in ORDERS} c[i] * x[i] <= B;

# Total weight cannot exceed the truck capacity
subject to Capacity:
    sum {i in ORDERS} w[i] * x[i] <= Q;
