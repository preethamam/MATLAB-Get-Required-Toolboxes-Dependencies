# Installation

There is nothing to compile or install. Clone the repository, or download `requiredToolboxes.m` on its own.

## Dependencies

| Need | Why |
| --- | --- |
| MATLAB R2016b or later | Recursive `dir` with `**`, and local functions in scripts |
| MATLAB R2019a or later | Only for `matlab -batch` runs from a terminal |
| The products your code uses | MATLAB identifies them from the installed files, so a product that is not installed may not be reported |

Run `ver` in MATLAB to list the installed products.

## Platforms

| Platform | Status |
| --- | --- |
| Windows | Tested with MATLAB R2025b |
| macOS, Linux | Untested. The script handles both kinds of path separator. |
| MATLAB Online | Untested |

Next: [Usage](usage.md).
