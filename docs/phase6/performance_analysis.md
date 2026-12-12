# Performance comparison

Source: original TKPROF reports in trace/. CPU and elapsed in seconds; displayed values rounded by TKPROF.

| Scope | Call | Visitor count | Visitor CPU / elapsed | Permit count | Permit CPU / elapsed |
|---|---|---:|---|---:|---|
| Non-recursive | Parse | 4 | 0.00 / 0.00 | 2 | 0.01 / 0.01 |
| Non-recursive | Execute | 4 | 0.00 / 0.00 | 2 | 0.00 / 0.01 |
| Non-recursive | Fetch | 0 | 0.00 / 0.00 | 0 | 0.00 / 0.00 |
| Recursive | Parse | 33 | 0.04 / 0.04 | 43 | 0.06 / 0.05 |
| Recursive | Execute | 166 | 0.17 / 0.19 | 47 | 0.12 / 0.13 |
| Recursive | Fetch | 242 | 0.01 / 0.01 | 58 | 0.01 / 0.01 |

Recursive totals: visitor 441 calls, 0.25 s elapsed, 616 query gets; permit 148 calls, 0.21 s elapsed, 2474 query gets. Both show zero physical disk reads in these totals. Permit uses more logical reads despite fewer calls. The sessions include setup and internal work, so these are not isolated procedure benchmarks.

Before: IDX_PERMIT_STATUS_DATE plus table access (plan 1841325593, cost 0). After: IDX_PERMIT_CAP_STATUS index range scan without table access (plan 3743215192, cost 1). This demonstrates a covering access path, not proven runtime improvement. Repeat equivalent workloads with warm cache and compare logical reads and elapsed time.
