# ============================================================
#  TASK 2 - Delivery Routing (TSP on the orders selected in Task 1)
#  Only Josephine's truck. Selected orders are FIXED.
#  Subtour elimination: single-commodity flow formulation.
# ============================================================

# ---------- Sets ----------
set ORDERS;                               # all customer orders 1..15
set NODES;                                # 0 = warehouse, 1..15 = customers
set SELECTED within ORDERS;               # orders selected in Task 1 (fixed)
set V = {0} union SELECTED;               # nodes the truck must visit
set ARCS = {j in V, l in V: j <> l};      # possible travel legs

# ---------- Parameters ----------
param product {ORDERS} symbolic;          # product name (reporting only)
param r {ORDERS} >= 0;                    # revenue ($)
param c {ORDERS} >= 0;                    # preparation cost ($)
param w {ORDERS} >= 0;                    # weight (kg)
param d {NODES, NODES} >= 0;              # distance between locations (km)
param p >= 0;                             # transportation cost ($/km)
param Q >= 0;                             # truck capacity (kg)

# ---------- Decision variables ----------
var x {ARCS} binary;                      # x[j,l] = 1 if the truck drives j -> l
var f {ARCS} >= 0;                        # load (kg) carried on arc j -> l

# ---------- Objective ----------
# Minimize total distance traveled (transport cost = p * distance)
minimize Total_Distance:
    sum {(j,l) in ARCS} d[j,l] * x[j,l];

# ---------- Constraints ----------
# Every node (warehouse and each selected customer) is left exactly once
subject to Leave_Once {j in V}:
    sum {l in V: l <> j} x[j,l] = 1;

# Every node (warehouse and each selected customer) is entered exactly once
subject to Enter_Once {l in V}:
    sum {j in V: j <> l} x[j,l] = 1;

# The truck leaves the warehouse carrying all selected orders
subject to Load_Out_Of_Warehouse:
    sum {l in SELECTED} f[0,l] = sum {i in SELECTED} w[i];

# Flow conservation: at customer i, the load drops by exactly w[i]
subject to Flow_Balance {i in SELECTED}:
    sum {j in V: j <> i} f[j,i] - sum {l in V: l <> i} f[i,l] = w[i];

# Load can only travel on used arcs and never exceeds truck capacity
subject to Flow_Capacity {(j,l) in ARCS}:
    f[j,l] <= Q * x[j,l];

# The truck returns to the warehouse empty
subject to Return_Empty {j in SELECTED}:
    f[j,0] = 0;
