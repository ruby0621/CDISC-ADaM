# CDISC-ADaM

## Overview
This repository demonstrates end-to-end **CDISC ADaM** analysis dataset derivation workflows in **SAS**, focusing on the Subject-Level Analysis Dataset (`ADSL`), Adverse Event Analysis Dataset (`ADAE`), and Efficacy Analysis Dataset (`ADEFF`). Built to showcase clean, traceable, analysis-ready clinical programming logic aligned with regulatory data standards (ADaM IG).

## Repository Structure
- `programs/`
  - [`03_adam_adsl.sas`](./03_adam_adsl.sas): Derives the CDISC-compliant `ADSL` dataset from SDTM domains (`DM`, `SUPPDM`, `EX`, etc.).
  - [`04_adam_adae.sas`](./04_adam_adae.sas): Derives the CDISC-compliant `ADAE` dataset from SDTM `AE` and `ADSL`.
  - [`06_adam_adeff.sas`](./06_adam_adeff.sas): Derives the CDISC-compliant `ADEFF` (BDS) dataset for efficacy endpoint and responder analyses (e.g., `XPPAIN`).
- `logs/`
  - [`03_adam_adsl.txt`](./03_adam_adsl.txt): Logs of file `03_adam_adsl.sas`.
  - [`04_adam_adae.txt`](./04_adam_adae.txt): Logs of file `04_adam_adae.sas`.
  - [`06_adam_adeff.txt`](./06_adam_adeff.txt): Logs of file `05_adam_adeff.sas`.
- `outputs/`
  - [`compare_adsl.pdf`](./compare_adsl.pdf): `PROC COMPARE` QC report for `ADSL`.
  - [`compare_adae.pdf`](./compare_adae.pdf): `PROC COMPARE` QC report for `ADAE`.

## Key Technical Highlights
- **Subject-Level Dataset (`ADSL`):** Derived planned and actual treatment variables (`TRT01P`, `TRT01PN`, `TRT01A`, `TRT01AN`), treatment start/end dates (`TRTSDT`, `TRTEDT`), and population flags (`SAFFL`, `ITTFL`, `EFFFL`).
- **Adverse Event Analysis (`ADAE`):** Merged `ADSL` treatment attributes into SDTM `AE`, derived numeric analysis start/end dates and study days (`ASTDT`, `AENDT`, `ASTDY`, `AENDY`), and handled partial date imputation where applicable.
- **Efficacy Analysis (`ADEFF`):** Structured BDS efficacy records for primary endpoint `XPPAIN` across analysis visits (`AVISIT`, `AVISITN`), change from baseline (`CHG`), and criterion evaluation flags (`CRIT1`, `CRIT1FL`) to support responder analysis and downstream TLF summaries.
- **Treatment-Emergent Flagging (`TRTEMFL`):** Programmed derivation logic to identify treatment-emergent adverse events (TEAEs) based on exposure timing windows relative to `TRTSDT` and `TRTEDT`.
- **Traceability & Occurrence Flags:** Retained core SDTM identifiers (`STUDYID`, `USUBJID`, `AESEQ`) for full traceability and derived analysis occurrence flags (e.g., `TRTEMFL`, `CRIT1FL`) to support downstream TLF summaries.
- **Metadata & QC Verification:** Enforced standardized variable lengths, labels, formats, and ordering using `ATTRIB` statements, and validated all analysis datasets with `PROC COMPARE` against independent QC programs.

## Environment & Author
- **Software:** SAS 9.4 / SAS OnDemand for Academics
- **Author:** Chun-Ju (Ruby) Yang
- **Credentials:** SAS Certified Advanced Programmer | SAS Certified Clinical Trials Programmer (Candidate, Jan 2027)
- **LinkedIn:** https://www.linkedin.com/in/chunju-yang-640873253/
