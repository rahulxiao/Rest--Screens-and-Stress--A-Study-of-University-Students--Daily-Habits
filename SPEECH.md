# Presentation speech (about 3-4 minutes)

**Opening**
Good morning. Our project asks one question: how are sleep, screen time and exercise related to stress among undergraduate students? We picked stress because many students feel it, and these three habits are things we can partly control.

**What we expected**
Before looking at any data, we expected more sleep to go with less stress, more screen time with more stress, and more exercise with less stress.

**How we collected data**
We used an anonymous, voluntary Google Form and got 30 complete responses. It is a convenience sample. We measured stress with ten questions, each scored 0 to 4, giving a total from 0 to 40. Four positively worded questions were reverse-scored. The ten items were consistent with each other, with a Cronbach's alpha of 0.82.

**What the sample looks like**
Average stress was about 22 out of 40. Students slept about 6.7 hours a night, used screens about 6 hours a day, and exercised only about 1.6 hours a week. Eight students did no exercise at all.

**Tests**
First, average sleep was not significantly different from the recommended 7 hours. Second, female students had a higher average stress than male students, 24.6 against 20.3. The p-value was 0.046, so the evidence is weak. Third, we found no association between gender and sleeping under 7 hours. We used Fisher's exact test because one expected count was below 5.

**Regression**
On its own, each habit had a positive relationship with stress. Together they explain about 43 percent of the differences in stress. When we control for the other two, only sleep stays significant: each extra hour of sleep goes with about 1.5 more stress points.

**The surprise**
This is the opposite of what we expected for sleep, and exercise was also positive. We do not think sleeping causes stress. Stressed students may sleep longer because they are exhausted, or exercise to cope. Exams or workload could affect both. It could also be chance in a small sample.

**Limitations**
Thirty students, not randomly chosen, mostly male. Hours were self-reported in ranges. Our stress scale is our own. The survey is a single moment, so we cannot claim cause.

**Time series**
[Add this after the series is collected: what was recorded, the trend, which forecast had the smaller error, and the next three days.]

**Closing**
So, in our sample these habits are related to stress, but not in the way we assumed, and a larger study over time is needed. Thank you. We are happy to take questions.

---

## Questions you may be asked
**Does more sleep cause stress?** No. This is an association from one point in time. The direction could be reversed, or something else could cause both.

**Why is sleep positive?** We do not know from this data. Exhaustion, exam timing or chance are possible reasons.

**What does R-squared 0.428 mean?** The three habits explain about 43% of the variation in stress in our sample. It is not the share of students predicted correctly.

**Why did screen time stop being significant?** It overlaps with sleep and exercise. Once they are in the model, it adds less.

**What does p = 0.046 mean?** If there were no real difference, a gap this large or larger would appear about 4.6% of the time.

**Why is the prediction interval wider than the confidence interval?** It includes individual variation as well as uncertainty about the average.

**Why not chi-square?** An expected count was 4.55, under 5.

**Why did you keep the unusual points?** They are possible values with no sign of error, and none had a Cook's distance above 0.5.
