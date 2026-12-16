# Sleep, Screen Time, Exercise and Stress: final project folder

## What is here
| File | What it is | Submit? |
|---|---|---|
| `Final_Report.docx` | The report | Yes (after filling the blanks below) |
| `analysis.R` | One script that makes every table, test and graph | Yes |
| `survey_data.csv` | 30 anonymised responses, numbers only | Yes |
| `time_series_data.csv` | Daily series. **Still empty** | Yes, once filled |
| `output/` | Graphs and `results.txt` made by the script | Optional |
| `supporting/` | Raw Google download, converter, data audit, form script | Keep as backup |
| `SPEECH.md` | What to say in the presentation, and likely questions | No |
| `BUS173_Project.Rproj` | Opens the folder in RStudio | Optional |

## Before you submit (not done)
1. **Time series (2 marks).** Put at least 20 days in order into `time_series_data.csv` (`day` = 1, 2, 3 ...; `screen_hours` as a decimal). Your phone's screen-time history may already cover this. A credible public series linked to the topic is also allowed by the guideline. Then run `analysis.R` and write section 6 of the report from the new output.
2. Cover page: section, group name, names, student IDs, instructor, date. Replace `[university]`.
3. Contribution table (Appendix B).
4. Add one or two sources of your own to the introduction; only the sleep benchmark is cited now.
5. Read the whole report and make sure every member can explain it.
6. Restart R and run `analysis.R` once from the top.

## How to run it
Double-click `BUS173_Project.Rproj`, open `analysis.R`, click **Source**. It reads the two CSV files and writes to `output/`. It needs only base R. A warning that the "Chi-squared approximation may be incorrect" is expected; that is why Fisher's test is reported.

## How the data got here
1. A Google Form with consent, gender, three habit questions (answered as ranges) and ten stress items (`supporting/create_google_form.gs`).
2. The download is `supporting/google_form_responses.csv`, unedited.
3. `supporting/convert_google_form.R` turns it into `survey_data.csv`: drops non-consent (none), turns each range into its midpoint, codes Never-Very often as 0-4.
4. `supporting/data_quality_audit.R` checks for duplicate rows and machine-like timing (result: `output/data_quality.txt`). No duplicates, irregular timing. Some responses arrived 7-9 seconds apart; be sure those were different people.

## Why each choice
| Choice | Why |
|---|---|
| Stress = sum of 10 items, items 4, 5, 7, 8 reversed | Those four are worded positively, so a high answer means less stress |
| Cronbach's alpha (0.82) | Shows the ten items measure something consistently |
| Range midpoints | Regression needs numbers; this makes values approximate |
| One-sample t-test, sleep vs 7 h | Benchmark from a cited health consensus (Watson et al., 2015) |
| Welch t-test, stress by gender | Two independent groups; does not assume equal spread |
| Fisher's exact test | One expected count is under 5, so chi-square is unreliable |
| Simple then multiple regression | First each habit alone, then each while holding the others constant |
| Partial F-test | Checks whether adding exercise improves the model |
| VIF | Checks the predictors are not near-copies of each other |
| Diagnostic plots, Cook's distance | Check the model's assumptions and influential points |
| Confidence and prediction intervals | Uncertainty for the average student and for one student |

## Main results
- Mean stress 21.87 / 40; mean sleep 6.67 h (not significantly different from 7, p = 0.132).
- Female 24.64 vs male 20.28 (p = 0.046, weak evidence).
- Model: stress = 7.36 + 1.51 sleep + 0.47 screen + 0.94 exercise; R-squared 0.428, p = 0.002.
- Only sleep is significant in the full model, and it is **positive**, opposite to what we expected. Exercise is also positive. Report this honestly; it is an association, not cause.
