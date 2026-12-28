# CDISC-ADaM

## Overview
This repository demonstrates end-to-end **CDISC ADaM** analysis dataset derivation workflows in **SAS**, focusing on the Subject-Level Analysis Dataset (`ADSL`) and Adverse Event Analysis Dataset (`ADAE`). Built to showcase clean, traceable, analysis-ready clinical programming logic aligned with regulatory data standards (ADaM IG).

## Repository Structure
- `programs/`
  - [`03_adam_adsl.sas`](./01_adam_adsl.sas): Derives the CDISC-compliant `ADSL` dataset from SDTM domains (`DM`, `SUPPDM`, `EX`, etc.).
  - [`04_adam_adae.sas`](./02_adam_adae.sas): Derives the CDISC-compliant `ADAE` dataset from SDTM `AE` and `ADSL`.
- `logs/`
  - [`03_adam_adsl.txt`](./01_adam_adsl.txt): Logs of file `03_adam_adsl.sas`.
  - [`04_adam_adae.txt`](./02_adam_adae.txt): Logs of file `04_adam_adae.sas`.
- `outputs/`
  - [`compare_adsl.pdf`](./compare_adsl.pdf): `PROC COMPARE` QC report for `ADSL`.
  - [`compare_adae.pdf`](./compare_adae.pdf): `PROC COMPARE` QC report for `ADAE`.

## Key Technical Highlights
- **Subject-Level Dataset (`ADSL`):** Derived planned and actual treatment variables (`TRT01P`, `TRT01PN`, `TRT01A`, `TRT01AN`), treatment start/end dates (`TRTSDT`, `TRTEDT`), and population flags (`SAFFL`, `ITTFL`, `EFFFL`).
- **Adverse Event Analysis (`ADAE`):** Merged `ADSL` treatment attributes into SDTM `AE`, derived numeric analysis start/end dates and study days (`ASTDT`, `AENDT`, `ASTDY`, `AENDY`), and handled partial date imputation where applicable.
- **Treatment-Emergent Flagging (`TRTEMFL`):** Programmed derivation logic to identify treatment-emergent adverse events (TEAEs) based on exposure timing windows relative to `TRTSDT` and `TRTEDT`.
- **Traceability & Occurrence Flags:** Retained core SDTM identifiers (`STUDYID`, `USUBJID`, `AESEQ`) for full traceability and derived analysis occurrence flags (e.g., `TRTEMFL`) to support downstream TLF summaries.
- **Metadata & QC Verification:** Enforced standardized variable lengths, labels, formats, and ordering using `ATTRIB` statements, and validated all analysis datasets with `PROC COMPARE` against independent QC programs.

## Environment & Author
- **Software:** SAS 9.4 / SAS OnDemand for Academics
- **Author:** Chun-Ju (Ruby) Yang
- **Credentials:** SAS Certified Advanced Programmer | SAS Certified Clinical Trials Programmer (Candidate, Jan 2027)
- **LinkedIn:** https://www.linkedin.com/in/chunju-yang-640873253/
