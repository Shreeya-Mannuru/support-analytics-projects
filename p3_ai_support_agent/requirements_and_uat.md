# AI Support Assistant: Requirements, Data Protection and UAT

## Problem
Every investigation starts with the same manual lookups: which tables exist, when it started, what the first error was. The assistant does these lookups. The analyst still makes the decision.

*The user needs below are my own, written from doing Projects 1 and 2. No real users were interviewed.*

## Requirements
| ID | As a support analyst, I need... | Tests |
|---|---|---|
| R1 | to see what data exists | UAT-01 |
| R2 | delivery health for any date range | UAT-02 |
| R3 | an incident timeline for any system | UAT-03 |
| R4 | certainty that the AI cannot change data or open other files | UAT-04 to 06 |
| R5 | personal and infrastructure details kept away from the AI | UAT-07, 08 |
| R6 | clear limits and readable errors | UAT-09, 10 |
| R7 | the AI to follow the team SOP | UAT-11 |
| R8 | to spot a log that went silent, not only one with errors | UAT-12 |

## Design
Claude Desktop -> MCP server (`server.py`, 6 tools) -> `agent.duckdb` (reduced copy, read-only)

## Data protection (GDPR-aware design)
| Principle | What was done |
|---|---|
| Data minimisation | Customer IDs, zip codes and review comments are never copied to the AI's database |
| Pseudonymisation | IPs, known hostnames and usernames are masked before the AI can read them |
| Integrity and confidentiality | Read-only database, no file or internet access, one SELECT at a time |

This is a design exercise, not legal compliance. Order IDs remain, so the data is not fully anonymous. Query results are sent to the AI provider, so a real deployment would need a data processing agreement and an EU transfer check.

## UAT
12 of 12 tests pass. Results are in `UAT_results.csv`. Release checks are in `release_validation.csv`.

**Defect found during testing:** the first masking test passed, but a manual check found a hostname and a username still visible. The test only looked for patterns already being masked. Both the masking and the test were fixed. **Lesson:** pattern masking only catches what you know about, so a new log source needs a manual sample check.
