# ============================================================
#  TASK 4 - Multiple Delivery Vehicles
#  Joint order selection, vehicle assignment and routing
#  (prize-collecting VRP with heterogeneous fleet)
#  Subtour elimination: single-commodity flow, one per vehicle.
# ============================================================

# ---------- Sets ----------
set ORDERS;                                   # customer orders 1..15
set NODES;                                    # 0 = warehouse, 1..15 = customers
set VEHICLES;                                 # vehicles 1..5
set AVAILABLE within VEHICLES;                # vehicles that can be used
set ARCS = {j in NODES, l in NODES: j <> l};  # all possible travel legs

# ---------- Parameters ----------
param product {ORDERS} symbolic;              # product name (reporting only)
param r {ORDERS} >= 0;                        # revenue ($)
param c {ORDERS} >= 0;                        # preparation cost ($)
param w {ORDERS} >= 0;                        # weight (kg)
param d {NODES, NODES} >= 0;                  # distance (km)
param driver {VEHICLES} symbolic;             # driver name (reporting only)
param q {VEHICLES} >= 0;                      # vehicle capacity (kg)
param f {VEHICLES} >= 0;                      # fixed activation cost ($)
param p >= 0;                                 # transportation cost ($/km)
param B >= 0;                                 # shared preparation budget ($)

# ---------- Decision variables ----------
var z {VEHICLES} binary;                      # z[k] = 1 if vehicle k is activated
var y {ORDERS, VEHICLES} binary;              # y[i,k] = 1 if order i is delivered by vehicle k
var x {ARCS, VEHICLES} binary;                # x[j,l,k] = 1 if vehicle k drives j -> l
var g {ARCS, VEHICLES} >= 0;                  # load (kg) of vehicle k on arc j -> l

# ---------- Objective ----------
# Profit = revenue - preparation - transportation - activation costs
maximize Total_Profit:
      sum {i in ORDERS, k in VEHICLES} (r[i] - c[i]) * y[i,k]
    - p * sum {(j,l) in ARCS, k in VEHICLES} d[j,l] * x[j,l,k]
    - sum {k in VEHICLES} f[k] * z[k];

# ---------- Constraints ----------
# Shared preparation budget
subject to Budget:
    sum {i in ORDERS, k in VEHICLES} c[i] * y[i,k] <= B;

# Each order is delivered by at most one vehicle (0 = rejected)
subject to Assign_Once {i in ORDERS}:
    sum {k in VEHICLES} y[i,k] <= 1;

# Unavailable vehicles cannot be activated (used in Task 5c)
subject to Availability {k in VEHICLES diff AVAILABLE}:
    z[k] = 0;

# An order can be assigned only to an activated vehicle
subject to Only_Active {i in ORDERS, k in VEHICLES}:
    y[i,k] <= z[k];

# An activated vehicle must serve at least one order
subject to Serve_At_Least_One {k in VEHICLES}:
    z[k] <= sum {i in ORDERS} y[i,k];

# Vehicle k leaves / enters customer i once if it serves i, never otherwise
subject to Leave_Customer {i in ORDERS, k in VEHICLES}:
    sum {l in NODES: l <> i} x[i,l,k] = y[i,k];

subject to Enter_Customer {i in ORDERS, k in VEHICLES}:
    sum {j in NODES: j <> i} x[j,i,k] = y[i,k];

# An activated vehicle leaves and returns to the warehouse exactly once
subject to Leave_Warehouse {k in VEHICLES}:
    sum {l in ORDERS} x[0,l,k] = z[k];

subject to Return_Warehouse {k in VEHICLES}:
    sum {j in ORDERS} x[j,0,k] = z[k];

# Vehicle k leaves the warehouse carrying all its assigned orders
subject to Load_Out_Of_Warehouse {k in VEHICLES}:
    sum {l in ORDERS} g[0,l,k] = sum {i in ORDERS} w[i] * y[i,k];

# Flow conservation: vehicle k drops exactly w[i] at each customer it serves
subject to Flow_Balance {i in ORDERS, k in VEHICLES}:
    sum {j in NODES: j <> i} g[j,i,k] - sum {l in NODES: l <> i} g[i,l,k] = w[i] * y[i,k];

# Load only on arcs used by vehicle k, never above its capacity
subject to Flow_Capacity {(j,l) in ARCS, k in VEHICLES}:
    g[j,l,k] <= q[k] * x[j,l,k];

# Every vehicle returns to the warehouse empty
subject to Return_Empty {j in ORDERS, k in VEHICLES}:
    g[j,0,k] = 0;
