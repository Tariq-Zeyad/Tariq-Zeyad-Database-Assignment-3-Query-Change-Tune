# Task 6 — Reading the Execution Plan

## Expected operators

Before running the query, I expected SQL Server to use these operators:

- Clustered Index Scan
- Compute Scalar
- Clustered Index Seek
- Nested Loops
- Sort

## Actual execution plan

The actual execution plan showed the following operators:

1. Clustered Index Scan
2. Compute Scalar
3. Sort
4. Clustered Index Seek
5. Nested Loops (Inner Join)
6. Parallelism (Gather Streams)
7. Top
8. Compute Scalar
9. Select

The main difference from my prediction was the **Parallelism (Gather Streams)** operator. I did not expect it to appear. SQL Server used it to bring together rows produced by parallel parts of the execution plan.

## Operator summary

| Operator | What it does |
|---|---|
| Clustered Index Scan | Reads rows from the clustered index and checks which invoices match the filter conditions. |
| Compute Scalar (near the scan) | Calculates a value used by the query, such as the remaining amount. |
| Sort | Sorts the qualifying rows by `Remaining` in descending order, as requested by the `ORDER BY` clause. |
| Clustered Index Seek | Finds the matching student profile rows using the clustered index. |
| Nested Loops (Inner Join) | Joins invoice rows to their matching student profile rows. |
| Parallelism (Gather Streams) | Combines rows coming from parallel execution streams. |
| Top | Limits the output to the first 15 rows, as requested by `TOP (15)`. |
| Compute Scalar (final) | Calculates the final scalar expression used in the output, including the urgency value. |
| Select | Returns the requested columns to the results grid. |

## Execution-plan numbers

| Operator | Estimated rows | Actual rows | Estimated operator cost |
|---|---:|---:|---:|
| Clustered Index Scan | 43,532 | 50,427 | 68% |
| Sort | 15 | 111 | 29% |
| Clustered Index Seek | 16 | 107 | 2% |
| Nested Loops | 15 | 111 | 0% |
| Parallelism (Gather Streams) | 15 | 15 | 1% |
| Top | 15 | 15 | 0% |

The scan returned more rows than SQL Server estimated: 50,427 actual rows compared with 43,532 estimated rows. The Sort and Nested Loops operators processed 111 actual rows, while the estimate shown was 15. The Clustered Index Seek also processed 107 actual rows compared with 16 estimated rows. The Top operator returned 15 rows, which matches the query.

The percentages shown in the plan are estimated operator costs. They are not percentages of the query's elapsed time.

## STATISTICS IO

The query returned **15 rows**.

| Table | Scan count | Logical reads | Physical reads | Read-ahead reads |
|---|---:|---:|---:|---:|
| StudentProfiles | 0 | 329 | 37 | 0 |
| Invoices | 9 | 2,674 | 3 | 2,538 |
| Worktable | 0 | 0 | 0 | 0 |

Logical reads count pages read from the buffer cache. Physical reads count pages read from storage, and read-ahead reads are pages SQL Server brought into memory in advance. The Worktable counters shown were all zero.

## STATISTICS TIME

- CPU time: **46 ms**
- Elapsed time: **854 ms** (about **0.85 seconds**)

CPU time is the time SQL Server spent doing processing work. Elapsed time is the total time taken by the query. The extra timing line in the output showed 0 ms CPU time and 0 ms elapsed time.

## What I learned

My main incorrect prediction was that I did not include Parallelism in the expected operators. The actual plan also showed that some row estimates were lower than the actual number of rows processed. The query returned the requested 15 rows, but SQL Server had to read and sort more rows before applying the Top operator.
