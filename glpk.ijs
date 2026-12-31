require 'dll'
cocurrent 'glpk'

verb define ''
select. UNAME
case. 'Darwin' do. lib =. 'libglpkwrap.dylib'
case. 'Win' do. lib =. 'glpkwrap.dll'
case. do. lib =. 'libglpkwrap.so'
end.
libglpkwrap =. 15!:20 jpath '~addons/math/glpk/', lib
if. 0 = libglpkwrap do.
sminfo 'glpkwrap library not found'
end.
assert. * libglpkwrap
glpk =. libglpkwrap 15!:21 'glpk'
assert. * glpk
glpk_def =: '0 ', (0 ": glpk), ' i  i i i &d i &i &i &d &d &i &i &d &i &d &i i * *d *d *i *d *d *d * *'
EMPTY
)

GLP_FR =: 1 NB. free (ignore)
GLP_LO =: 2 NB. lower bound
GLP_UP =: 3 NB. upper bound
GLP_DB =: 4 NB. double bound (_b / b)
GLP_FX =: 5 NB. fixed (equal)

GLP_CV =: 1 NB. continuours
GLP_IV =: 2 NB. integer
GLP_BV =: 3 NB. binary

GLP_MIN =: 1 NB. minimize
GLP_MAX =: 2 NB. maximize

GLP_MSG_OFF =: 0 NB. no output
GLP_MSG_ERR =: 1 NB. errors and warnings
GLP_MSG_ON  =: 2 NB. normal output
GLP_MSG_ALL =: 3 NB. full output
GLP_MSG_DBG =: 4 NB. debug output

GLP_SF_GM   =: 1   NB. geometric mean scaling
GLP_SF_EQ   =: 16  NB. equilibration scaling
GLP_SF_2N   =: 32  NB. round scale factors to power of two
GLP_SF_SKIP =: 64  NB. skip if problem is well scales
GLP_SF_AUTO =: 128 NB. auto scaling

GLP_PRIMAL =: 1 NB. two-phase primal simplex
GLP_DUALP  =: 2 NB. two-phase dual simplex, switch to primal on failure
GLP_DUAL   =: 3 NB. two-phase dual simplex

GLP_PT_STD =: 16b11 NB. textbook pricing
GLP_PT_PSE =: 16b22 NB. steepest edge pricing

GLP_BR_FFV =: 1 NB. first fractional variable
GLP_BR_LFV =: 2 NB. last fractional variable
GLP_BR_MFV =: 3 NB. most fractional variable
GLP_BR_DTH =: 4 NB. heuristic by Driebeck and Tomlin
GLP_BR_PCH =: 5 NB. hybrid pseudocost heuristics

GLP_BT_DFS =: 1 NB. depth first search
GLP_BT_BFS =: 2 NB. breadth first search
GLP_BT_BLB =: 3 NB. best local bound
GLP_BT_BPH =: 4 NB. best projection heuristics

GLP_RT_STD  =: 16b11 NB. standard "textbook"
GLP_RT_HAR  =: 16b22 NB. Harris' two-pass ratio test
GLP_RT_FLIP =: 16b33 NB. long-step (flip-flop) ratio test

GLP_UNDEF   =: 1 NB. undefined
GLP_FEAS    =: 2 NB. feasible
GLP_INFEAS  =: 3 NB. infeasible
GLP_UNFEAS  =: 4 NB. unfeasible
GLP_OPT     =: 5 NB. optimal
GLP_UNBOUND =: 6 NB. unbound

NB. usage: [params] glpk c a b sense ctype lb ub vartype
NB. c: objective function
NB. a: constraint matrix
NB. b: rhs
NB. sense: MIN = 1, MAX = 2
NB. ctype: FREE = 1, LO = 2, UP = 3, DB = 4, FX = 5
NB. vartype: CV = 1, IV = 2, BV = 3
NB. params: ('option1';'value1'),...,:('optionN';'valueN')
NB. returns: rc; xopt; fopt; status; lambda; redcost
NB. status: UNDEF = 1, FEAS = 2, INFEAS = 3, NOFEAS = 4, OPT = 5, UNBND = 6
NB. on success: (0, GLP_OPT) -: rc, status
glpk =: verb define
(0 2 $ a:) glpk y
:
'c a_in b sense ctype lb ub vartype' =. y
a_s =. $. a_in
'n m' =. $ a_s
c =. m ($,) c
nz =. 7 $. a_s
NB. rn, cn and a are used as 1-based indices / arrays
'rn cn' =. |: (_1, _1) , 1 + 4 $. a_s
a =. _. , 5 $. a_s

b =. n ($,) b
ctype =. n ($,) ctype
assert. ctype e. GLP_FR, GLP_LO, GLP_UP, GLP_DB, GLP_FX
lb =. m ($,) lb
freelb =. __ = lb
ub =. m ($,) ub
freeub =. _ = ub
vartype =. m ($,) vartype
assert. vartype e. GLP_CV, GLP_IV, GLP_BV
ismip =. +./ 1 ~: vartype
xopt =. m $ 0.
fmin =. ,0.
status =. ,0
lambda =. n $ 0.
redcost =. m $ 0.
time =. ,0.

NB. get parameter or default
getparm_d =. {{ (((<m) ,~ ]) {::~ (<y) i.~ [)/@|: x }}

options =. ;:'msglev dual price itlim outfrq branch btrack presol rtest tmlim outdly tolbnd toldj tolpiv objll objul tolint tolobj scale lpsolver'
if. * # x do.
assert. options e.~ {. |: x
end.
INT_MAX =. 1 -~ 2 ^ 31
msglev =. x GLP_MSG_ERR getparm_d 'msglev'
assert. msglev e. GLP_MSG_OFF, GLP_MSG_ERR, GLP_MSG_ON, GLP_MSG_ALL, GLP_MSG_DBG
dual =. x GLP_PRIMAL getparm_d 'dual'
assert. dual e. GLP_PRIMAL, GLP_DUALP, GLP_DUAL
price =. x GLP_PT_PSE getparm_d 'price'
assert. price e. GLP_PT_STD, GLP_PT_PSE
itlim =. x INT_MAX getparm_d 'itlim'
assert. itlim >: 0
outfrq =. x 200 getparm_d 'outfrq'
branch =. x GLP_BR_DTH getparm_d 'branch'
assert. branch e. GLP_BR_FFV, GLP_BR_LFV, GLP_BR_MFV, GLP_BR_DTH, GLP_BR_PCH
btrack =. x GLP_BT_BPH getparm_d 'btrack'
assert. btrack e. GLP_BT_DFS, GLP_BT_BFS, GLP_BT_BLB, GLP_BT_BPH
presol =. x 1 getparm_d 'presol'
assert. presol e. 0 1
rtest =. x GLP_RT_HAR getparm_d 'rtest'
assert. rtest e. GLP_RT_STD, GLP_RT_HAR, GLP_RT_FLIP
tmlim =. x INT_MAX getparm_d 'tmlim'
outdly =. x 0 getparm_d 'outdly'
tolbnd =. x 1e_7 getparm_d 'tolbnd'
toldj =. x 1e_7 getparm_d 'toldj'
tolpiv =. x 1e_10 getparm_d 'tolpiv'
objll =. x __ getparm_d 'objll'
objul =. x _ getparm_d 'objul'
tolint =. x 1e_5 getparm_d 'tolint'
tolobj =. x 1e_7 getparm_d 'tolobj'
scale =. x GLP_SF_EQ getparm_d  'scale'
assert. scale e. GLP_SF_GM, GLP_SF_EQ, GLP_SF_2N, GLP_SF_SKIP, GLP_SF_AUTO
lpsolver =. x 1 getparm_d 'lpsolver'
assert. lpsolver e. 1 2
save_pb =. 0
save_fn =. ,''

params =. mema 128
assert. * params
(2 ic msglev) memw params, 0 4 2
(2 ic dual) memw params, 4 4 2
(2 ic price) memw params, 8 4 2
(2 ic itlim) memw params, 12 4 2
(2 ic outfrq) memw params, 16 4 2
(2 ic branch) memw params, 20 4 2
(2 ic btrack) memw params, 24 4 2
(2 ic presol) memw params, 28 4 2
(2 ic rtest) memw params, 32 4 2
(2 ic tmlim) memw params, 36 4 2
(2 ic outdly) memw params, 40 4 2
(2 fc tolbnd) memw params, 48 8 2
(2 fc toldj) memw params, 56 8 2
(2 fc tolpiv) memw params, 64 8 2
(2 fc objll) memw params, 72 8 2
(2 fc objul) memw params, 80 8 2
(2 fc tolint) memw params, 88 8 2
(2 fc tolobj) memw params, 96 8 2
(2 ic scale) memw params, 104 4 2
(2 ic lpsolver) memw params, 108 4 2
(2 ic save_pb) memw params, 112 4 2
(2 ic 0) memw params, 116 4 2

arg =. sense;m;n;c;nz;rn;cn;a;b;ctype;freelb;lb;freeub;ub;vartype;ismip;(<params);xopt;fmin;status;lambda;redcost;time;(<0);<(<0)
ret =. glpk_def cd arg
memf params

(0, 18 + i.5) { ret
)

NB. map rc to text
glpker =: ] { [: cutopen (0 : 0)"_
no error
invalid basis
singular matrix
ill-conditioned matrix
invalid bounds
solver failed
objective lower limit reached
objective upper limit reached
iteration limit exceeded
time limit exceeded
no primal feasible solution
no dual feasible solution
root LP optimum not provided
search terminated by application
relative mip gap tolerance reached
no primal/dual feasible solution
no convergence
numerical instability
invalid data
result out of range
)
