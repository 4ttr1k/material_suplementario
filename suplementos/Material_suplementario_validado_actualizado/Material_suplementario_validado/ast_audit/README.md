# AST audit artifacts

- `results/` contains the per-repository AST import exports and summaries from the supplied audit run.
- `concordance/` contains the detailed AST–Java edge comparison, summary CSV, workbook, and its original readme.
- `../AST_JAVA_CONCORDANCIA.md` explains the scope-aligned interpretation: 5,117 matching Java edges, with no missing Java edges in the aligned scope. This is agreement between extractors, not accuracy against a manually labelled oracle.

The raw AST totals include files or dependency types outside the Java graph scope. Use the aligned comparison fields and the stated scope when interpreting agreement.
