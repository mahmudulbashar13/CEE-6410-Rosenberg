$ontext
CEE 6410 Fall 2020
Optimization of Charging and Operational Strategies for a Robotaxi Ride-Hailing Fleet

Model Formulation:

Assumptions
    The project covers a small urban area similar to Logan, Utah. The population is around 55000 [8].
    There is one zone with a warehouse. 
    The model operating time is 8 am to 8 pm throughout one single day. The hours are grouped into 3 windows, morning (8am to 12pm), afternoon (12pm to 4 pm) and evening (4pm to 8pm).
    The maximum demand is known in advance, and it varies in each hour. Ride hail operations are around 0.5 % of all trips in US [9] and using Logan’s population and on average 3.37 trips per person per day  [10] and with a 0.5% multiplier that comes around 720 trips per day. A more conservative assumption of 700 trips was made.
    A total pool of 100 vehicles starts in the warehouse with a full battery. In each hour depending on the demand the model decides how many more vehicles to deploy. A deployed vehicle stats deployed for the rest of the window and cannot go back to warehouse.
    A vehicle can have any of the four statuses: Not deployed, Deployed but Idle, Deployed and on trip, Deployed and charging.
    The battery holds 8 units and the vehicle drives a constant 60mph. Based on that a fully charged vehicle can do 120 miles in 2hours. Waiting time between trips and loading and offloading passenger timing were not consider. Based on that an EV vehicle mileage assumption [Ref] One unit is equivalent to 4.5 kWh.
    Partial charging is allowed. A vehicle can charge up to maximum capacity battery at most 50 % int one hour. A total charge takes 2 hours.
    Cost is assumed as 13 cents per kWh for morning, 10 cents for afternoon and 16 cents for evening, averaging to 13 cents which matches the residential customer pricing for electricity in UTAH [Ref]
    A flat operational cost of 3.19 dollar is made based on [Ref]
    Trip durations are fixed. And a vehicle can only complete a total number of 4 trips per hour. Each trip uses one battery unit
    The number of charges is assumed to be 25 as 1/4th of the total vehicles.
    A revenue from trip is fixed 16 dollars, based on ride hail rates in Logan. [Ref.]
Dimensions, Parameters and Decision Variables
The problem has three dimensions: vehicles, time and status of the vehicles. The different windows (morning, afternoon and evening) are a feature of the time dimension. The decisions include the status of each vehicle in each hour, trips served by each vehicle in each hour, battery charged for each vehicle in each hour, and battery level of each vehicle at the end of each hour. The detailed list of dimensions, parameters and decision variables is provided in Table 1.

Table 1: Sets and Parameters
Symbol  Description Dimension   Unit    Value
v∈V v = 1,2,3… N    set Vehicles    
t∈T Hours of the day.   set Hour    t = 1, 2, …12 (8 am to 8 pm) at start of the day t=0
s∈S The status of each vehicle each hour.   set None    Not deployed = ND, Deployed but Idle = ID, Charging = CH, On Trips =TR
N   Number of vehicles in the pool = 100    Scalar  Vehicles    100
Q   Most trips one vehicle can serve in an hour = 4 Scalar  Trips   4
B   Maximum Battery Capacity of each vehicle = 8 units (1 Unit = the energy for one trip)   Scalar  Battery Units   8
G   Most battery units that can be added to one vehicle in one hour = 4 units. (50% of the battery) Scalar  Battery Units   4
K   Chargers in the zone    Scalar  Chargers    50
D(t)    Maximum trips demanded in hour t    T   Trips   63,63,56,56,49,42,42,35,84,91,70,49
R   Revenue per trip    Scalar  $ per trip  16
P(w)    Electricity prices for charging per window w    T   $ per kWh   0.18 (t = 1 to 4), 0.15 (t = 5 to 8), 0.20 (t = 9 to 12)
E   Energy in one battery unit  Scalar  kWh per battery unit    4.5
c(t)    Charging cost per battery unit in hour t
c(t)=P(t)*E T   $ per battery unit  0.81 (t=1 to 4), 0.675(t=5 to 8), 0.90(t=9 to 12)
f   Flat operating cost of one deployed vehicle for each hour t scalar  $ per vehicle-hour  3.19

Table 2: Decision variables and derived quantities
Symbol  Description Dimension   Unit    Type
x(s,v,t)    1 if the vehicle v has status s in hour t, otherwise 0  S*V*T   none    binary
y(v,t)  Trips served by vehicle v in hour t
    V*T trips   Integer, 0 to Q
z(v,t)  Battery units added to vehicle v in hour t  V*T Battery units   Continuous≥0

n(s,t)=∑_(v∈V)▒〖x(s,v,t)〗   vehicles with status s in hour t    S*T vehicles    calculated
d(t)    vehicles deployed in hour t (charging, idle or on trips)    T   vehicles    integer ≥0
a(t)    vehicles moved from the warehouse to deployed in hour t T   vehicles    integer ≥0
b(v,t)  Battery level of vehicle v in battery units at the end of hour t    V*T Battery units   Continuous≥0

Objective function:
The model maximizes the profit Z for the 12 hours, in dollars.
█(max⁡〖Z=R*∑_(v∈V,t∈T)▒〖y(v,t)-∑_(v∈V,t∈T)▒〖c(t)*z(v,t)-f*∑_(v∈V,t∈T)▒[1-x(ND,v,t)] 〗〗〗  #(1) )

Constraints:
    Each vehicle has exactly one status at every hour.

█(∑_(s∈S )▒〖x(s,v,t)=1,∀ v∈V,t∈T〗  #(2) )


    At the start of the day every vehicle is at the warehouse.

█(x(ND,v,0)=1,∀ v∈V #(3) )


    Once a vehicle is deployed, it can never go back to the warehouse. After deployment it stays deployed for the rest of the hours. 
█(x(ND,v,t)≤x(ND,v,t-1),∀ v∈V,t∈T #(4) )

    A vehicle on trip serves a minimum of 1 trip and a maximum of Q trips. Therefore, the total number of trips in each hour t, is limed by this constraint.

█(x(TR,v,t)≤y(v,t)≤Q*x(TR,v,t),∀ v∈V,t∈T  #(5) )



    Battery balance for each vehicle.
█(b(v,t)=b(v,t-1)- y(v,t)+z(v,t),∀ v∈V,t∈T #(6) )

    At the beginning of the time t , the charge of each vehicle should be sufficient for the trips assigned for that vehicle. Each charging unit serves one trip.

█(b(v,t-1)≥y(v,t),∀ v∈V,t∈T #(7) )


    For every vehicle at the start of the day the battery is at its capacity.
█(b(v,0)=B,∀ v∈V #(8) )

    Battery cannot exceed capacity or fall below 0.
█(0≤b(v,t)≤B,∀ t∈T,v∈V #(9) )

    The number of chargers is limited. So, at any time t, the number of charging vehicles cannot exceed the number of chargers.
█(∑_(v∈V)▒〖x(CH,v,t)≤K,∀ t∈T 〗#(10) )

    Charge can only be added when the vehicle is charging, and at most G units per hour.

█(z(v,t)≤G*x(CH,v,t),∀ t∈T,v∈V #(11) )


    Trips served in an hour cannot exceed the demand of that hour.
█(∑_(v∈V)▒〖y(v,t)≤D(t),∀ t∈T〗  #(12) )

    Vehicle balance: every vehicle is in the warehouse or deployed, so the total always equals the pool.
█(n(ND,t)+n(ID,t)+n(CH,t)+n(TR,t)=N,∀ t∈T #(13) )


    Deployed vehicles: charging, idle or on trips in hour t.

█(d(t)=n(ID,t)+n(CH,t)+n(TR,t),∀ t∈T #(14) )



    Deployed balance: the vehicles deployed in the last hour, plus the new ones taken from the warehouse.
█(d(t)=d(t-1)+a(t)  ∀ t∈T,with d(0)=0 #(15) )



    Warehouse balance: vehicles leave the warehouse only, and none return.

█(n(ND,t)=n(ND,t-1)-a(t)  ,with n(ND,0)=N,a(t)≥0,∀ t∈T #(16) )


Variable Types:
    x(s,v,t)∈{0,1} binary variable.
    y(v,t)∈{0,1,2,…,Q} integer variable.
    0≤b(v,t)≤B non-negative continuous variable.
    z(v,t)≥0, non-negative continuous variable.



Programmed by David E. Rosenberg
October 26, 2015
Updated October 23, 2018
david.rosenberg@usu.edu
$offtext

*****************************************
* Equation numbers (1) to (16) follow Robotaxi_Mathematical_Model.

*1. Define the sets
SETS v  vehicles / v1*v100 /
     t  time points (t0 = start of the day) / t0*t12 /
     h(t) hours of the day (8 am to 8 pm) / t1*t12 /
     s  status of a vehicle / ND, ID, CH, TR /;

*2. Define the input data
Parameter baseDemand(t) trips demand in each hour (700 per day)
   / t1 63, t2 63, t3 56, t4 56, t5 49, t6 42, t7 42, t8 35, t9 84, t10 91, t11 70, t12 49 /;

Parameter price(t) electricity price in each hour ($ per kWh)
   / t1 0.18, t2 0.18, t3 0.18, t4 0.18, t5 0.15, t6 0.15, t7 0.15, t8 0.15,
     t9 0.20, t10 0.20, t11 0.20, t12 0.20 /;



Scalars
   nVeh      number of vehicles in the pool                      / 100 /
   maxTrips  max trips per vehicle per hour                      / 4   /
   battCap   battery capacity (1 unit = energy of one trip)      / 8   /
   maxCharge max battery units added in one charging hour        / 4   /
   chargers  number of chargers                                  / 50  /
   revenue   revenue per trip ($)                                / 16  /
   kwhUnit   energy in one battery unit (kWh)                    / 4.5 /
   opCost    operating cost per deployed vehicle per hour ($)    / 3.19 /;

Parameter demand(t) trips demand in each hour used in the run;
Parameter chargeCost(t) charging cost per battery unit ($);
demand(t)     = baseDemand(t);
chargeCost(t) = price(t)*kwhUnit;

*3. Define the decision variables
BINARY VARIABLES state(s,v,t);
INTEGER VARIABLES trips(v,t);
POSITIVE VARIABLES charged(v,t), battery(v,t), count(s,t), deployedVeh(t), added(t);
VARIABLE profit;
trips.UP(v,t)   = maxTrips;
charged.UP(v,t) = maxCharge;
battery.UP(v,t) = battCap;


*4. Define the equations
Equations
    obj                  1 Revenue from trips - Charging cost - Operating cost
    oneStatus(v,t)       2 Each vehicle has exactly one status in every hour
    startWarehouse(v)    3 Every vehicle is in the warehouse at the start of the day
    noReturn(v,t)        4 A deployed vehicle never goes back to the warehouse
    tripMin(v,t)         5 A vehicle on trips serves at least 1 trip
    tripMax(v,t)         5 A vehicle serves at most maxTrips trips and only when on trips
    startBattery(v)      8 Every battery is full at the start of the day
    battBal(v,t)         6 Battery balance of each vehicle
    battEnough(v,t)      7 Battery at the start of the hour covers the trips
    chargerLimit(t)      10 The vehicles charging can not exceed the chargers
    chargeLink(v,t)      11 Charge is added only when charging and at most maxCharge
    dem(t)               12 The trips served in an hour can not exceed demand
    countDef(s,t)        Number of vehicles with each status in each hour
    fleetBal(t)          13 Vehicle balance: warehouse + deployed = pool
    deployedDef(t)       14 Deployed vehicles = idle + charging + on trips
    deployBal(t)         15 Deployed balance: last hour plus the new vehicles
    whBal(t)             16 Warehouse balance: vehicles leave and none return
    orderVeh(v,t)        vehicles deploy in numerical order (symmetry breaking);

obj..  profit =e= revenue*sum((v,h), trips(v,h))
                  - sum((v,h), chargeCost(h)*charged(v,h))
                  - opCost*sum((v,h), 1 - state('ND',v,h));

* oneStatus, countDef and deployedDef also hold at t0 (the start of the day).
* With (3) they give the starting values: n(ND,0) = N and d(0) = 0.
oneStatus(v,t)..        sum(s, state(s,v,t)) =e= 1;
startWarehouse(v)..     state('ND',v,'t0') =e= 1;
noReturn(v,t)$h(t)..    state('ND',v,t) =l= state('ND',v,t-1);
tripMin(v,t)$h(t)..     trips(v,t) =g= state('TR',v,t);
tripMax(v,t)$h(t)..     trips(v,t) =l= maxTrips*state('TR',v,t);
startBattery(v)..       battery(v,'t0') =e= battCap;
battBal(v,t)$h(t)..     battery(v,t) =e= battery(v,t-1) - trips(v,t) + charged(v,t);
battEnough(v,t)$h(t)..  trips(v,t) =l= battery(v,t-1);
chargerLimit(t)$h(t)..  sum(v, state('CH',v,t)) =l= chargers;
chargeLink(v,t)$h(t)..  charged(v,t) =l= maxCharge*state('CH',v,t);
dem(t)$h(t)..           sum(v, trips(v,t)) =l= demand(t);

countDef(s,t)..         count(s,t) =e= sum(v, state(s,v,t));
fleetBal(t)$h(t)..      sum(s, count(s,t)) =e= nVeh;
deployedDef(t)..        deployedVeh(t) =e= count('ID',t) + count('CH',t) + count('TR',t);
deployBal(t)$h(t)..     deployedVeh(t) =e= deployedVeh(t-1) + added(t);
whBal(t)$h(t)..         count('ND',t) =e= count('ND',t-1) - added(t);
*This following equation was added as the simulation will not stop after 7200 s
orderVeh(v,t)$(h(t) and ord(v) < card(v))..  state('ND',v,t) =l= state('ND',v+1,t); 



Model robotaxiModel / all /;
option optcr = 0, reslim = 7200, threads = 4, mip = highs;

*5. Solve the model and save the results
Solve robotaxiModel using mip maximizing profit;

Parameter chargingNow(t), unitsCharged(t);
Scalars totalTrips, totalDemand, maxCharging, totalUnits;

chargingNow(h)  = count.l('CH',h);
unitsCharged(h) = sum(v, charged.l(v,h));
totalTrips      = sum((v,h), trips.l(v,h));
totalDemand     = sum(h, demand(h));
maxCharging     = smax(h, chargingNow(h));
totalUnits      = sum(h, unitsCharged(h));


display profit.l, deployedVeh.l, chargingNow, unitsCharged, totalTrips, totalDemand, maxCharging, totalUnits;