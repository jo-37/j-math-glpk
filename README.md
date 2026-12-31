# math/glpk

J interface to the GNU Linear Programming Kit
# Introduction
This is an interface from J to the [GNU Linear Programming Kit](https://www.gnu.org/software/glpk/) (GLPK) library.
It uses an implementation from [GNU Octave](https://octave.org/) to orchestrate all actions that are required to solve an (integer, mixed) linear program with a single call.

Consider using the addon
[`math/misc/simplexnr`](https://code.jsoftware.com/wiki/Addons/math/misc#simplexnr) - which is part of the addons library - before trying to install `math/glpk`.
For a standard linear program, `simplexnr` will probably be the better choice (unless `math/glpk` has already been installed).

Benefits from using `glpk` over `simplexnr` are:

- The variables' ranges are specified separately.
This does not add any functionality, as the ranges may be expressed as constraints as well.
In some cases it _may_ make a problem description simpler.
- The solution of the dual problem as well as the reduced costs are provided.
- There is a large number of options to adjust the solver.
- GLPK is capable of solving integer or mixed linear programs, which
is probably the crucial difference to a pure simplex implementation.
# Installation
The installation of `math/glpk` requires some manual steps on all platforms.
## Prerequisites

Install the GLPK library and development files from [source](https://www.gnu.org/software/glpk/) or use your system's package manager.

For Debian Linux, the packages are named `libglpk40` and `libglpk-dev`.
Packages for other distributions, as well as Windows or Mac packages seem to be available.

## Install the J addon
Use the J installer
```j
install 'github:jo-37/j-math-glpk'
```
This installs the J script only.
The following steps are required nonetheless.
## Download
Get `math/glpk` from GitHub:
```sh
git clone https://github.com/jo-37/j-math-glpk.git
```
## Build the Interface
Go to the `src` folder in the downloaded repository and compile/link the wrapper library.
Then copy the generated library to J's `addons/math/glpk` folder.

The last step may require superuser/administrator privileges.

### Linux

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
cp build/libglpkwrap.so <J_BASE_DIR>/addons/math/glpk/
```
or simply:
```bash
gcc -shared -fPIC -o libglpkwrap.so glpk_aoi.c -lglpk
cp libglpkwrap.so <J_BASE_DIR>/addons/math/glpk/
```

### Windows
**!!Untested!!**
#### Requirements

- [CMake](https://cmake.org/download/) 3.16 or newer
- A C compiler (GCC, Clang, or MSVC)
- The development files for `glpk`

Using Visual Studio (MSVC):

```powershell
cmake -S . -B build
cmake --build build --config Release
cp 'build\glpkwrap.dll' '<J_BASE_DIR>\math\glpk'
```

Using MinGW-w64:

```bash
cmake -S . -B build -G "MinGW Makefiles"
cmake --build build --config Release
cp 'build\glpkwrap.dll' '<J_BASE_DIR>\math\glpk'
```

### macOS
**!!Untested!!**
#### Requirements:
- Xcode Command Line Tools
- CMake 3.16 or newer
- The development package for `glpk`

Install the build tools if necessary:

```bash
xcode-select --install
brew install cmake
```

Build the library:

```bash
cmake -S . -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH="$(brew --prefix)"

cmake --build build
cp build/libglpkwrap.dylib <J_BASE_DIR>/addons/math/glpk/
```

# Usage
Solve a linear program using the GNU GLPK library.

The LP can be of the form
```
    [ min | max ] C'*x
    subject to

    A*x [ "=" | "<=" | ">=" ] b
      x >= LB
      x <= UB
```
Additionally, the types of `x` may be restricted to integer or binary.

In J:
```j
load 'math/glpk'

'rc status xopt fopt lambda redcost' =: glpk_glpk_ c;a;b;sense;ctype;lb;ub;vartype
```

## Arguments

- c

    A n-sized list containing the objective function coefficients.

- a

    A (n x m) matrix containing the constraints coefficients.

- b

    A m-sized list containing the right-hand side value for each constraint
    in the constraint matrix.

- sense
    - 1 (`GLP_MIN`)

        Minimize the objective function.

    - 2 (`GLP_MAX`)

        Maximize the objective function.

- ctype

    A m-sized list containing the sense of each constraint in the
    constraint matrix.
    Each element of the array may be one of the following
    values

    - 1 (`GLP_FR`)

        A free (unbounded) constraint (the constraint is ignored).

    - 2 (`GLP_LO`)

        An inequality constraint with a lower bound.

    - 3 (`GLP_UP`)

        An inequality constraint with an upper bound.

    - 4 (`GLP_DB`)

        An inequality constraint with equal lower and upper bounds.

    - 5 (`GLP_FX`)

        An equality constraint.

- lb

    A n-sized list containing the lower bound on each of the variables.

- ub

    A n-sized list containing the upper bound on each of the variables.

- vartype

    A n-sized list containing the types of the variables.

    - 1 (`GLP_CV`)

        A continuous variable.

    - 2 (`GLP_IV`)

        An integer variable.

    - 3 (`GLP_BV`)

        A binary variable.
        Lower and upper bound are ignored and set to zero resp. one.

List arguments are forced to a size defined by the shape of the matrix `a`.
Longer lists are truncated and shorter lists are extended (cyclic).
A single value may be provided if all elements of a list shall have the same value.


- param (optional left argument)

    An array of key/value pairs with any of following keys used to define the behavior
    of solver. Missing options take on default values, so you
    only need to set the values that you wish to change from the default.

    `('key1';val1), ... ,: ('keyN';valN)`

    Integer parameters:

    - msglev (default: 1)

        Level of messages output (to `stderr`) by solver routines:

        - 0 (`GLP_MSG_OFF`)

            No output.

        - 1 (`GLP_MSG_ERR`)

            Error and warning messages only.

        - 2 (`GLP_MSG_ON`)

            Normal output.

        - 3 (`GLP_MSG_ALL`)

            Full output (includes informational messages).

        - 4 (`GLP_MSG_DBG`)

            Debug output.

    - scale (default: 16)

        Scaling option. The values can be combined with the bitwise
        OR operator and may be the following:

        - 1 (`GLP_SF_GM`)

            Geometric mean scaling.

        - 16 (`GLP_SF_EQ`)

            Equilibration scaling.

        - 32 (`GLP_SF_2N`)

            Round scale factors to power of two.

        - 64 (`GLP_SF_SKIP`)

            Skip if problem is well scaled.

        Alternatively, a value of 128 (`GLP_SF_AUTO`) may be also specified, in which case the routine chooses the scaling options
        automatically.

    - dual (default: 1)

        Simplex method option:

        - 1 (`GLP_PRIMAL`)

            Use two-phase primal simplex.

        - 2 (`GLP_DUALP`)

            Use two-phase dual simplex, and if it fails, switch
            to the primal simplex.

        - 3 (`GLP_DUAL`)

            Use two-phase dual simplex.

    - price (default: 0x22)

        Pricing option (for both primal and dual simplex):

        - 0x11 (`GLP_PT_STD`)

            Textbook pricing.

        - 0x22 (`GLP_PT_PSE`)

            Steepest edge pricing.

    - itlim (default: intmax)

        Simplex iterations limit. It is decreased by one each time
        when one simplex iteration has been performed, and reaching
        zero value signals the solver to stop the search.

    - outfrq (default: 200)

        Output frequency, in iterations. This parameter specifies how
        frequently the solver sends information about the solution to
        the standard output.

    - branch (default: 4)

        Branching technique option (for MIP only):

        - 1 (`GLP_BR_FFV`)

            First fractional variable.

        - 2 (`GLP_BR_LFV`)

            Last fractional variable.

        - 3 (`GLP_BR_MFV`)

            Most fractional variable.

        - 4 (`GLP_BR_DTH`)

            Heuristic by Driebeck and Tomlin.

        - 5 (`GLP_BR_PCH`)

            Hybrid pseudocost heuristic.

    - btrack (default: 4)

        Backtracking technique option (for MIP only):

        - 1 (`GLP_BT_DFS`)

            Depth first search.

        - 2 (`GLP_BT_BFS`)

            Breadth first search.

        - 3 (`GLP_BT_BLB`)

            Best local bound.

        - 4 (`GLP_BT_BPH`)

            Best projection heuristic.

    - presol (default: 1)

        If this flag is set, the simplex solver uses the built-in LP
        presolver. Otherwise the LP presolver is not used.

    - lpsolver (default: 1)

        Select which solver to use. If the problem is a MIP problem
        this flag will be ignored.

        - 1 Revised simplex method.

        - 2 Interior point method.

    - rtest (default: 0x22)

        Ratio test technique:

        - 0x11 (`GLP_RT_STD`)

            Standard ("textbook").

        - 0x22 (`GLP_RT_HAR`)

            Harris' two-pass ratio test.

        - 0x33 (`GLP_RT_FLIP`)

            long-step (flip-flop) ratio test

    - tmlim (default: intmax)

        Searching time limit, in milliseconds.

    - outdly (default: 0)

        Output delay, in seconds. This parameter specifies how long
        the solver should delay sending information about the solution
        to the standard output.

    Real parameters:

    - tolbnd (default: 1e-7)

        Relative tolerance used to check if the current basic solution
        is primal feasible. It is not recommended that you change
        this parameter unless you have a detailed understanding of
        its purpose.

    - toldj (default: 1e-7)

        Absolute tolerance used to check if the current basic solution
        is dual feasible. It is not recommended that you change this
        parameter unless you have a detailed understanding of its
        purpose.

    - tolpiv (default: 1e-10)

        Relative tolerance used to choose eligible pivotal elements of
        the simplex table. It is not recommended that you change
        this parameter unless you have a detailed understanding of
        its purpose.

    - objll (default: -INFINITY)

        Lower limit of the objective function. If the objective function
        reaches this limit and continues decreasing, the solver stops
        the search. This parameter is used in the dual simplex method
        only.

    - objul (default: INFINITY)

        Upper limit of the objective function. If the objective function
        reaches this limit and continues increasing, the solver stops
        the search. This parameter is used in the dual simplex only.

    - tolint (default: 1e-5)

        Relative tolerance used to check if the current basic solution
        is integer feasible. It is not recommended that you change
        this parameter unless you have a detailed understanding of
        its purpose.

    - tolobj (default: 1e-7)

        Relative tolerance used to check if the value of the objective
        function is not better than in the best known integer feasi-
        ble solution. It is not recommended that you change this
        parameter unless you have a detailed understanding of its
        purpose.

Output values:

- rc

    Solver return code. Use `glpker` to convert `rc` to a textual representation.

- xopt

    The optimizer (the value of the decision variables at the optimum).

- fopt

    The optimum value of the objective function.

- status

    Status of the optimization.

    - 1 (`GLP_UNDEF`)

        Solution status is undefined.

    - 2 (`GLP_FEAS`)

        Solution is feasible.

    - 3 (`GLP_INFEAS`)

        Solution is infeasible.

    - 4 (`GLP_NOFEAS`)

        Problem has no feasible solution.

    - 5 (`GLP_OPT`)

        Solution is optimal.

    - 6 (`GLP_UNBND`)

        Problem has no unbounded solution.

- lambda

    Dual variables.

- redcost

    Reduced costs.

All above used symbolic constants are defined in the `glpk` locale.

# EXAMPLES

## A standard case

A modified example from the GLPK documentation, with an extra variable
to avoid a square matrix:
```
    Maximize
     obj: + 10 x_1 + 6 x_2 + 4 x_3 - x_4

    Subject To
     r_1: + x_1 + x_2 + x_3 + x_4 <= 100
     r_2: + 10 x_1 + 4 x_2 + 5 x_3 + x_4 <= 600
     r_3: + 2 x_1 + 2 x_2 + 6 x_3 + x_4 <= 300
```
The solution is straightforward:
```j
   load 'math/glpk'
   coinsert 'glpk'

]'rc xopt fopt status lambda redcost' =: ('msglev';GLP_MSG_ALL) glpk 10 6 4 1; (1 1 1 1, 10 4 5 1 ,: 2 2 6 1); 100 600 300; GLP_MAX; GLP_UP; 0; _; GLP_CV
┌─┬───────────────────┬───────┬─┬──────────────────┬───────────────┐
│0│33.3333 66.6667 0 0│733.333│5│3.33333 0.666667 0│0 0 _2.66667 _3│
└─┴───────────────────┴───────┴─┴──────────────────┴───────────────┘
```

# COPYRIGHT AND LICENSE

Copyright 2026 Jörg Sommrey

This library is free software; you may redistribute it and/or
modify it under the terms of the GNU GENERAL PUBLIC LICENSE Version 3.
See LICENSE.

# SEE ALSO

The Octave Manual:
[https://docs.octave.org/latest/Linear-Programming.html](https://docs.octave.org/latest/Linear-Programming.html)

The GNU Linear Programming Kit:
[https://www.gnu.org/software/glpk/](https://www.gnu.org/software/glpk/)

The GLPK reference manual is included in the GLPK distribution.
