# ============================================================
#  TASK 3 - Joint Order Selection and Routing
#  (prize-collecting TSP, only Josephine's truck)
#  Subtour elimination: single-commodity flow formulation.
# ============================================================

# ---------- Sets ----------
set ORDERS;                                 # customer orders 1..15
set NODES;                                  # 0 = warehouse, 1..15 = customers
set ARCS = {j in NODES, l in NODES: j <> l};# all possible travel legs

# ---------- Parameters ----------
param product {ORDERS} symbolic;            # product name (reporting only)
param r {ORDERS} >= 0;                      # revenue ($)
param c {ORDERS} >= 0;                      # preparation cost ($)
param w {ORDERS} >= 0;                      # weight (kg)
param d {NODES, NODES} >= 0;                # distance (km)
param p >= 0;                               # transportation cost ($/km)
param B >= 0;                               # preparation budget ($)
param Q >= 0;                               # truck capacity (kg)

# ---------- Decision variables ----------
var y {ORDERS} binary;                      # y[i] = 1 if order i is accepted
var x {ARCS} binary;                        # x[j,l] = 1 if the truck drives j -> l
var f {ARCS} >= 0;                          # load (kg) carried on arc j -> l

# ---------- Objective ----------
# Profit = revenue - preparation cost - transportation cost
maximize Total_Profit:
      sum {i in ORDERS} (r[i] - c[i]) * y[i]
    - p * sum {(j,l) in ARCS} d[j,l] * x[j,l];

# ---------- Constraints ----------
# Preparation budget
subject to Budget:
    sum {i in ORDERS} c[i] * y[i] <= B;

# A customer is left once if its order is accepted, never otherwise
subject to Leave_Customer {i in ORDERS}:
    sum {l in NODES: l <> i} x[i,l] = y[i];

# A customer is entered once if its order is accepted, never otherwise
subject to Enter_Customer {i in ORDERS}:
    sum {j in NODES: j <> i} x[j,i] = y[i];

# The truck makes at most one route (0 = empty plan allowed)
subject to Leave_Warehouse:
    sum {l in ORDERS} x[0,l] <= 1;

# The truck returns to the warehouse if (and only if) it left it
subject to Return_Warehouse:
    sum {j in ORDERS} x[j,0] = sum {l in ORDERS} x[0,l];

# The truck leaves the warehouse carrying all accepted orders
subject to Load_Out_Of_Warehouse:
    sum {l in ORDERS} f[0,l] = sum {i in ORDERS} w[i] * y[i];

# Flow conservation: at an accepted customer the load drops by w[i]
subject to Flow_Balance {i in ORDERS}:
    sum {j in NODES: j <> i} f[j,i] - sum {l in NODES: l <> i} f[i,l] = w[i] * y[i];

# Load only on used arcs, never above truck capacity
# (this also enforces total weight <= Q on the first leg)
subject to Flow_Capacity {(j,l) in ARCS}:
    f[j,l] <= Q * x[j,l];

# The truck returns to the warehouse empty
subject to Return_Empty {j in ORDERS}:
    f[j,0] = 0;
