# Term-Project-STAT-410
Project 1: Estimating SFU Burnaby Student Height

A field survey that estimates the average height of SFU students on the Burnaby campus, using a two-stage sample with post-stratification by sex.

**Result:** 172.52 cm, standard error 0.70 cm, 95% confidence interval 171.12 to 173.92 cm (n = 70).

## The question

What is the average height of SFU students taking classes at Burnaby who are on campus on a weekday between November 2 and November 20, 2026? There is no list of students to sample from, so the survey samples times and places instead of individuals.

## Design

1. **Frame:** 14 weekdays × 4 start times (10:00, 11:30, 13:00, 14:30) × 4 sites (Convocation Mall, AQ pond, library entrance, Transportation Centre) = 224 sessions of 40 minutes.
2. **Stage one:** 8 sessions drawn at random without replacement.
3. **Stage two:** in each session, approach every 9th person crossing a fixed line. The interval comes from a 15-minute pilot count (38 people).
4. **Post-stratification:** sex is recorded at measurement and the two group means are weighted by SFU Graph ST-12 shares (2,544 women, 2,420 men).
5. **Field rules:** refusals are recorded and never replaced. Height is measured shoes off, to the nearest cm, with one tape. No names or student numbers are collected.

## Main results

| Quantity | Value |
| --- | --- |
| Students approached / refused | 88 / 18 (20.5%) |
| Students measured | 70 (36 women, 34 men) |
| Mean, women / men | 166.69 cm / 178.65 cm |
| Post-stratified mean | 172.52 cm |
| Standard error | 0.70 cm |
| 95% confidence interval | 171.12 to 173.92 cm |
| Cluster-robust 95% interval (8 sessions) | 171.00 to 174.04 cm |
| Design effect vs. unweighted simple random sample | 0.495 |

The margin of error covers sampling error only. The report discusses coverage, weighting, non-response and measurement bias separately.

## Files

| File | Contents |
| --- | --- |
| `height_data.csv` | The 70 anonymous measurements: ID, session, date, start time, site, sex, height (cm) |
| `height_survey_calcs.R` | R script that reproduces every number in the report |
| `SFU Height Survey Final Report Plain Language.pdf` | Final report (10 pages) |
| `SFU Height Survey Formula Sheet.pdf` | Formulas used, slide by slide |
| `SFU Height Survey Presentation.pptx` | Presentation slides with speaker notes and backup slides |

## Reproducing the results

1. Open R or RStudio with the project folder as the working directory.
2. Run:

   ```r
   source("height_survey_calcs.R")
   ```

The script reads `height_data.csv` and prints the planning figures, group summaries, post-stratified estimate, confidence intervals, design effect, cluster checks and bias illustrations. It uses base R only.

## Data

`height_data.csv` has one row per measured student and no identifying information.

| Column | Meaning |
| --- | --- |
| `ID` | Anonymous ID number |
| `Session` | S1 to S8 |
| `Date`, `Start` | Session date and start time |
| `Site` | CM, AQ, LIB or TC |
| `Sex` | F or M |
| `Height_cm` | Measured height to the nearest cm |

## Limitations

- The result applies to Burnaby weekday students reached at four central sites, not to all SFU students.
- The gender weights come from Graph ST-12 (new undergraduates, Fall 2025, all campuses), which is only a proxy for the target population.
- One refusal in five cannot be corrected for, because refusers were not measured.
- With 8 sessions, the check for clustering has only 7 degrees of freedom.

## Source of the weights

Simon Fraser University, Institutional Research and Planning, Graph ST-12, *New Undergraduate Headcount by Faculty and Gender, Fall 2025* (prepared January 26, 2026).
