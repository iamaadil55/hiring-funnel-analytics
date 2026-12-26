# Hiring Funnel and AI Screening Analytics

Portfolio project on **synthetic data** (no real people or companies), built with AI assistance.

## Questions
Applicants per job, funnel drop-off, source of hire, offer acceptance, days to offer, AI score against outcomes.

## Tools
Python (data generation), BigQuery SQL (cleaning and analysis), Excel (VLOOKUP, COUNTIFS, charts).

## Files
- `generate_data.py`, `jobs.csv`, `applications.csv`, `offers.csv`
- `01_clean_and_source.sql`: removes duplicates, standardises source names, hire rate by source
- `02_analysis.sql`: the other metrics
- `Hiring_Dashboard.xlsx`: dashboard
- `Weekly_Report.md`: findings and actions

## Limitations
Patterns are built into the generator. Recruiter shortlisting uses the AI score, so outcomes by score are biased.
