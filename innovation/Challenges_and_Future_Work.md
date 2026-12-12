# Challenges and future work

## Challenges and solutions
- Raw data: 10 duplicates, 12 missing booking dates, 6 price strings with USD suffix. Deduplicated, quarantined missing dates and converted prices; 978 rows loaded.
- Oracle connectivity: ORA-01017 resolved by correcting viewer authentication; employee and viewer connections verified separately.
- Security: five invalid triggers recompiled; eight enabled and valid after Phase VI checks. Test Mode rolls back business transactions; audit records remain.
- Performance: capacity/status composite index removed table access from the demonstrated plan; no measured runtime improvement claimed.

## Future work
- Confirm dataset provenance and licence for the actual 17-field CSV; obtain approval for synthetic data or replace with authorized real data.
- Maintain a complete official holiday calendar; only two holiday fixtures currently exist.
- Add payment/refund reconciliation, unique payment rules, production authentication, TLS and privacy controls.
- Add future-date booking validation and load/concurrency testing; historical dates were used for the demonstration.
- Export actual Oracle source to replace reconstructed scripts and test a fresh installation.
