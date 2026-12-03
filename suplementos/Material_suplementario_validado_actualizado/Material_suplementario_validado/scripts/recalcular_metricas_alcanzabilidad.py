#!/usr/bin/env python3
"""Recompute Table 6 concentration/criticality metrics from Java reference graphs.

Input: ../grafos_java_referencia/*.graph.json
Output: ../tablas/metricas_alcanzabilidad_recalculadas.csv

Dep(v) is the set of OTHER modules that can reach v through directed dependency
edges. The starting module itself is excluded, including for cyclic modules.
The top 10% uses ceil(0.10*n) modules. Criticality is |Dep(v)|/(n-1) >= theta.
Only Python's standard library is required.
"""
from __future__ import annotations
import csv
import json
import math
from pathlib import Path
from statistics import median

HERE = Path(__file__).resolve().parent
GRAPH_DIR = HERE.parent / "grafos_java_referencia"
OUT = HERE.parent / "tablas" / "metricas_alcanzabilidad_recalculadas.csv"
PROJECTS = [
    ("express", "Express"),
    ("axios", "Axios"),
    ("redux", "Redux"),
    ("zustand", "Zustand"),
    ("vue-runtime-core", "Vue runtime-core"),
    ("execa", "Execa"),
    ("eslint", "ESLint"),
    ("webpack", "Webpack"),
]
THRESHOLDS = (0.10, 0.25, 0.50)

def gini(values: list[int]) -> float:
    ordered = sorted(values)
    total = sum(ordered)
    n = len(ordered)
    if not n or total == 0:
        return 0.0
    weighted = sum((2 * (i + 1) - n - 1) * value
                   for i, value in enumerate(ordered))
    return weighted / (n * total)

def dependent_counts(names: list[str], adjacency: list[list[int]]) -> tuple[list[int], list[int]]:
    n = len(names)
    reverse = [[] for _ in range(n)]
    indegree = [0] * n
    for source, targets in enumerate(adjacency):
        for target in targets:
            reverse[target].append(source)
            indegree[target] += 1

    counts = []
    for target in range(n):
        seen = set()
        stack = list(reverse[target])
        while stack:
            node = stack.pop()
            if node in seen:
                continue
            seen.add(node)
            stack.extend(reverse[node])
        seen.discard(target)  # Dep(v) counts other modules, not v itself.
        counts.append(len(seen))
    return counts, indegree

rows = []
for slug, display in PROJECTS:
    path = GRAPH_DIR / f"{slug}.graph.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    names = data["names"]
    adjacency = data["adj"]
    if len(names) != len(adjacency):
        raise ValueError(f"{slug}: names/adj length mismatch")
    n = len(names)
    edge_count = sum(len(x) for x in adjacency)
    deps, indegree = dependent_counts(names, adjacency)
    total_pairs = sum(deps)
    k = math.ceil(0.10 * n)
    top_pairs = sum(sorted(deps, reverse=True)[:k]) / total_pairs if total_pairs else 0.0
    total_edges = sum(indegree)
    top_arcs = sum(sorted(indegree, reverse=True)[:k]) / total_edges if total_edges else 0.0
    row = {
        "project": slug,
        "modules": n,
        "edges": edge_count,
        "median_dependents": median(deps),
        "max_dependents": max(deps, default=0),
        "gini_dependents": f"{gini(deps):.3f}",
        "top_10_percent_reachable_pairs_pct": f"{100 * top_pairs:.1f}",
        "top_10_percent_direct_arcs_pct": f"{100 * top_arcs:.1f}",
        "critical_modules_10pct": sum(v / (n - 1) >= THRESHOLDS[0] for v in deps) if n > 1 else 0,
        "critical_modules_25pct": sum(v / (n - 1) >= THRESHOLDS[1] for v in deps) if n > 1 else 0,
        "critical_modules_50pct": sum(v / (n - 1) >= THRESHOLDS[2] for v in deps) if n > 1 else 0,
    }
    rows.append(row)

with OUT.open("w", newline="", encoding="utf-8-sig") as f:
    writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
    writer.writeheader()
    writer.writerows(rows)

print(f"Saved: {OUT}")
for row in rows:
    print(row)
