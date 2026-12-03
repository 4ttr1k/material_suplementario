# Public entry modules used for Table 6

The paths in `tablas/entry_modules_table6.csv` are relative to each pinned source-repository root. They document the exact files used as DFS starting points for the accessibility analysis. The selection follows the package `main`/`exports` fields and documented entry structure; for Execa, it lists the six relative modules imported directly by the root `index.js` at the analyzed revision.

This file makes the entry selection inspectable and reproducible. It does not change the graph extraction scope or the reported Table 6 aggregates.
