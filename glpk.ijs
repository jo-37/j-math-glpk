require 'dll'

NB. usage: [params] glpk c ar b sense ctype lb ub vartype
NB. c: objective function
NB. a: constraint matrix
NB. b: rhs
NB. sense: MIN = 1, MAX = 2
NB. ctype: FREE = 1, LO = 2, UP = 3, DB = 4, FX = 5
NB. vartype: CV = 1, IV = 2, BV = 3
NB. params: ('option1';'value1'),...,:('optionN';'valueN')
NB. returns: status; xopt; fopt; lambda; redcost
NB. status: UNDEF = 1, FEAS = 2, INFEAS = 3, NOFEAS = 4, OPT = 5, UNBND = 6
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
lb =. m ($,) lb
freelb =. __ = lb
ub =. m ($,) ub
freeub =. _ = ub
vartype =. m ($,) vartype
ismip =. +./ 1 ~: vartype
xopt =. m $ 0.
fmin =. ,0.
status =. ,0
lambda =. n $ 0.
redcost =. m $ 0.
time =. ,0.

NB. get parameter or default
getparm_d =. {{ (((<m) ,~ ]) {::~ (<y) i.~ [)/@|: x }}

INT_MAX =. 1 -~ 2 ^ 31
msglev =. x 1 getparm_d 'msglev'
assert. msglev e. 0 1 2 3 4
dual =. x 1 getparm_d 'dual'
assert. dual e. 1 2 3
price =. x 34 getparm_d 'price'
assert. price e. 17 34
itlim =. x INT_MAX getparm_d 'itlim'
assert. itlim >: 0
outfrq =. x 200 getparm_d 'outfrq'
branch =. x 4 getparm_d 'branch'
assert. branch e. 1 2 3 4 5
btrack =. x 4 getparm_d 'btrack'
assert. btrack e. 1 2 3 4
presol =. x 1 getparm_d 'presol'
assert. presol e. 0 1
rtest =. x 34 getparm_d 'rtest'
assert. rtest e. 17 34
tmlim =. x INT_MAX getparm_d 'tmlim'
outdly =. x 0 getparm_d 'outdly'
tolbnd =. x 1e_7 getparm_d 'tolbnd'
toldj =. x 1e_7 getparm_d 'toldj'
tolpiv =. x 1e_10 getparm_d 'tolpiv'
objll =. x _ getparm_d 'objll'
objul =. x __ getparm_d 'objul'
tolint =. x 1e_5 getparm_d 'tolint'
tolobj =. x 1e_7 getparm_d 'tolobj'
scale =. x 16 getparm_d 'scale'
assert. 1 = 0 128 I. scale
lpsolver =. x 1 getparm_d 'lpsolver'
assert. lpsolver e. 1 2
save_pb =. 0
save_fn =. ,''

params =. mema 128
assert. * params
(2 ic msglev) memw params,   0 4 2
(2 ic dual) memw params,   4 4 2
(2 ic price) memw params,   8 4 2
(2 ic itlim) memw params,  12 4 2
(2 ic outfrq) memw params,  16 4 2
(2 ic branch) memw params,  20 4 2
(2 ic btrack) memw params,  24 4 2
(2 ic presol) memw params,  28 4 2
(2 ic rtest) memw params,  32 4 2
(2 ic tmlim) memw params,  36 4 2
(2 ic outdly) memw params,  40 4 2
(2 fc tolbnd) memw params,  48 8 2
(2 fc toldj) memw params,  56 8 2
(2 fc tolpiv) memw params,  64 8 2
(2 fc objll) memw params,  72 8 2
(2 fc objul) memw params,  80 8 2
(2 fc tolint) memw params,  88 8 2
(2 fc tolobj) memw params,  96 8 2
(2 ic scale) memw params, 104 4 2
(2 ic lpsolver) memw params, 108 4 2
(2 ic save_pb) memw params, 112 4 2
(2 ic 0) memw params, 116 4 2

libglpkwrap =. 15!:20 jpath '~Lib/libglpkwrap.so'
assert. * libglpkwrap
glpk =. libglpkwrap 15!:21 'glpk'
assert. * glpk
def =. '0 ', (0 ": glpk), ' i  i i i &d i &i &i &d &d &i &i &d &i &d &i i * *d *d *i *d *d *d * *'
arg =. sense;m;n;c;nz;rn;cn;a;b;ctype;freelb;lb;freeub;ub;vartype;ismip;(<params);xopt;fmin;status;lambda;redcost;time;(<0);<(<0)

ret =. def cd arg

memf params
assert. 0 = 0 {:: ret

(20 18 19 21 22) { ret
)
