## BUS 173 Group Project: sleep, screen time, exercise and stress
## Needs only base R. Put survey_data.csv and time_series_data.csv next to this file,
## then open BUS173_Project.Rproj in RStudio, open this file and click Source.
## Tables and test results go to output/results.txt, graphs to output/*.png.

# 0. Setup and import -----------------------------------------------------------
rm(list = ls())
dir.create("output", showWarnings = FALSE)

raw    <- read.csv("survey_data.csv", na.strings = c("", "NA"), strip.white = TRUE)
series <- read.csv("time_series_data.csv", na.strings = c("", "NA"))

if (nrow(raw) == 0)
  stop("survey_data.csv is empty. Add the survey responses first.")

items <- paste0("pss", 1:10)
nums  <- c("sleep_hours", "screen_time", "exercise_hours")
stopifnot(all(c("participant_id", "gender", items, nums) %in% names(raw)),
          all(c("day", "screen_hours") %in% names(series)),
          all(sapply(raw[c(items, nums)], is.numeric)))   # text such as "7 hours" stops here

sink("output/results.txt", split = TRUE)
options(width = 120)
save_png <- function(name, w = 1800, h = 1400) png(file.path("output", name), width = w, height = h, res = 200)
show <- function(title) cat("\n=====", title, "=====\n")

# 1. Data audit and cleaning ----------------------------------------------------
show("1. Audit of raw data")
str(raw)
print(summary(raw))
print(colSums(is.na(raw)))
cat("Duplicate IDs:", sum(duplicated(raw$participant_id)), "\n")
cat("Identical answer rows (check by hand):", sum(duplicated(raw[-1])), "\n")

in_range <- function(x, lo, hi) !is.na(x) & x >= lo & x <= hi
complete <- complete.cases(raw[c("gender", items, nums)])
possible <- in_range(raw$sleep_hours, 0, 16) & in_range(raw$screen_time, 0, 20) &
  in_range(raw$exercise_hours, 0, 40) &
  apply(raw[items], 1, function(r) all(r %in% 0:4))
unique_id <- !duplicated(raw$participant_id)
keep <- complete & possible & unique_id

cat("Rows:", nrow(raw), "| incomplete:", sum(!complete),
    "| impossible values:", sum(complete & !possible),
    "| repeated ID:", sum(!unique_id), "| kept:", sum(keep), "\n")
cat("Excluded participant_id:", raw$participant_id[!keep], "\n")
project <- raw[keep, ]
stopifnot(nrow(project) >= 30)

# Stress score: items 4, 5, 7, 8 are positively worded, so reverse them
reverse <- c("pss4", "pss5", "pss7", "pss8")
scored <- project[items]
scored[reverse] <- 4 - scored[reverse]
project$stress <- rowSums(scored)
project$gender <- factor(project$gender)
project$short_sleep <- factor(ifelse(project$sleep_hours < 7, "Under 7 h", "7 h or more"))

vars <- c("stress", nums)
labels <- c(stress = "Stress (10-item score, 0-40)", sleep_hours = "Sleep (hours/night)",
            screen_time = "Screen time (hours/day)", exercise_hours = "Exercise (hours/week)")

# 2. Descriptive statistics -----------------------------------------------------
show("2. Descriptive statistics")
describe <- function(x) c(n = length(x), mean = mean(x), median = median(x), variance = var(x),
                          sd = sd(x), min = min(x), Q1 = unname(quantile(x, .25)),
                          Q3 = unname(quantile(x, .75)), max = max(x), IQR = IQR(x))
desc <- round(sapply(project[vars], describe), 2)
print(desc)
write.csv(desc, "output/descriptives.csv")
print(table(project$gender))
cat("\nMean stress by gender\n"); print(aggregate(stress ~ gender, data = project, FUN = mean))
cat("\nSD of stress by gender\n"); print(aggregate(stress ~ gender, data = project, FUN = sd))

# 2b. Frequency distributions (sleep, screen and exercise are range midpoints)
show("2b. Frequency distributions")
for (v in nums) { cat("\n", labels[v], "- count by range midpoint\n"); print(table(project[[v]])) }
stress_levels <- c("Never", "Almost never", "Sometimes", "Fairly often", "Very often")
item_freq <- sapply(project[items], function(x) table(factor(x, levels = 0:4)))
rownames(item_freq) <- stress_levels
cat("\nStress items: answer counts (raw answers, before reverse-scoring)\n"); print(item_freq)
write.csv(item_freq, "output/stress_item_frequencies.csv")

# Internal consistency of the home-made stress score (Cronbach's alpha, after reverse-scoring)
alpha <- 10 / 9 * (1 - sum(apply(scored, 2, var)) / var(rowSums(scored)))
cat("\nCronbach's alpha of the 10 stress items:", round(alpha, 3), "\n")

# 3. Graphs ---------------------------------------------------------------------
save_png("01_histograms.png")
par(mfrow = c(2, 2))
for (v in vars) {
  d <- density(project[[v]])
  h <- hist(project[[v]], plot = FALSE)
  hist(project[[v]], probability = TRUE, col = "lightblue", ylim = c(0, max(d$y, h$density)),
       main = paste("Distribution of", v), xlab = labels[v])
  lines(d, col = "navy", lwd = 2)
}
dev.off()

save_png("02_boxplots.png")
par(mfrow = c(2, 2))
for (v in vars) boxplot(project[[v]], main = v, ylab = labels[v], col = "lightblue")
dev.off()

save_png("03_stress_by_gender.png")
boxplot(stress ~ gender, data = project, col = "lightblue",
        main = "Stress by Gender", xlab = "Gender", ylab = labels["stress"])
dev.off()

save_png("04_scatterplots.png", 2400, 900)
par(mfrow = c(1, 3))
for (v in nums) {
  plot(project[[v]], project$stress, pch = 19, xlab = labels[v], ylab = labels["stress"],
       main = paste("Stress vs", v))
  abline(lm(project$stress ~ project[[v]]), col = "firebrick", lwd = 2)
}
dev.off()

save_png("05_scatterplot_matrix.png")
pairs(project[vars], pch = 19, col = "navy", main = "Scatterplot Matrix")
dev.off()

save_png("06_gender_barplot.png")
barplot(table(project$gender), col = "lightblue", main = "Participants by Gender",
        xlab = "Gender", ylab = "Count")
dev.off()

save_png("09_frequency_distributions.png", 2000, 1600)
par(mfrow = c(2, 2))
for (v in nums) barplot(table(project[[v]]), col = "lightblue", main = paste("Frequency:", v),
                        xlab = paste(labels[v], "- range midpoint"), ylab = "Count")
barplot(table(project$short_sleep), col = "lightblue", main = "Sleeping under 7 hours", xlab = "", ylab = "Count")
dev.off()

save_png("10_stress_item_answers.png", 2400, 1400)
barplot(item_freq, beside = TRUE, col = c("white", "lightblue", "skyblue", "steelblue", "navy"),
        names.arg = 1:10, xlab = "Stress item (items 4, 5, 7, 8 are positively worded)", ylab = "Count",
        main = "Answers to the ten stress items", legend.text = stress_levels,
        args.legend = list(x = "topright", cex = 0.8))
dev.off()

# 4. Inferential procedures -----------------------------------------------------
show("4.1 One-sample t-test: mean sleep vs 7 hours")
print(t.test(project$sleep_hours, mu = 7, alternative = "two.sided", conf.level = 0.95))

# Small Other / Prefer-not-to-say groups cannot support a test; they stay in the regression.
two <- droplevels(subset(project, gender %in% c("Female", "Male")))
cat("Used in gender tests:", nrow(two), "of", nrow(project), "\n")

if (nlevels(two$gender) == 2 && min(table(two$gender)) >= 2) {
  show("4.2 Welch t-test: stress by gender")
  print(t.test(stress ~ gender, data = two, var.equal = FALSE, conf.level = 0.95))

  show("4.3 Chi-square: gender and short sleep")
  tab <- table(two$gender, two$short_sleep)
  print(tab)
  chi <- chisq.test(tab)
  print(chi)
  cat("Expected counts\n"); print(round(chi$expected, 2))
  cat("Standardized residuals\n"); print(round(chi$stdres, 2))
  if (any(chi$expected < 5)) {
    cat("An expected count is below 5: report Fisher's exact test instead.\n")
    print(fisher.test(tab))
  }
} else {
  cat("Tests 4.2 and 4.3 skipped: need at least 2 Female and 2 Male responses. Collect more.
")
}

# 5. Correlation and simple regression ------------------------------------------
show("5. Correlation matrix")
print(round(cor(project[vars]), 3))
for (v in nums) {
  show(paste("Simple regression: stress ~", v))
  print(cor.test(project$stress, project[[v]]))
  m <- lm(reformulate(v, "stress"), data = project)
  print(summary(m))
  print(confint(m))
}

# 6. Multiple regression and model comparison -----------------------------------
show("6. Multiple regression")
full <- lm(stress ~ sleep_hours + screen_time + exercise_hours, data = project)
print(summary(full))
print(confint(full, level = 0.95))

show("6. Model comparison (without vs with exercise)")
reduced <- lm(stress ~ sleep_hours + screen_time, data = project)
cat("Adjusted R2 reduced:", summary(reduced)$adj.r.squared, "\n")
cat("Adjusted R2 full:   ", summary(full)$adj.r.squared, "\n")
print(anova(reduced, full))

show("6. Variance inflation factors (above 5 suggests multicollinearity)")
print(round(sapply(nums, function(v)
  1 / (1 - summary(lm(reformulate(setdiff(nums, v), v), data = project))$r.squared)), 2))

# 7. Diagnostics ----------------------------------------------------------------
save_png("07_diagnostics.png")
par(mfrow = c(2, 2))
plot(full)
dev.off()

show("7. Unusual observations (check accuracy; do not delete just for being unusual)")
flag <- abs(rstandard(full)) > 2 | cooks.distance(full) > 4 / nrow(project)
print(cbind(project[flag, c("participant_id", vars)],
            rstandard = round(rstandard(full)[flag], 2),
            cooks = round(cooks.distance(full)[flag], 3)))

# 8. Confidence and prediction intervals ----------------------------------------
show("8. Predictions: row 1 = average student, row 2 = screen time 1 SD above mean")
scenario <- as.data.frame(t(colMeans(project[nums])))[c(1, 1), ]
scenario$screen_time[2] <- scenario$screen_time[2] + sd(project$screen_time)
print(scenario, row.names = FALSE)
cat("Confidence interval (mean response)\n")
print(predict(full, newdata = scenario, interval = "confidence", level = 0.95))
cat("Prediction interval (one student)\n")
print(predict(full, newdata = scenario, interval = "prediction", level = 0.95))

# 9. Time-series supplement -----------------------------------------------------
show("9. Time series")
if (nrow(series) == 0) {
  cat("Skipped: time_series_data.csv is empty. The guideline needs at least 20 ordered observations.\n")
} else {
series <- series[order(series$day), ]
n <- nrow(series)
stopifnot(n >= 20, !anyNA(series$screen_hours), all(diff(series$day) == 1))
y <- series$screen_hours
ma3 <- stats::filter(y, filter = rep(1/3, 3), sides = 1)

save_png("08_time_series.png", 2000, 1200)
plot(series$day, y, type = "o", pch = 19, main = "Daily Screen Time", xlab = "Day", ylab = "Hours")
lines(series$day, ma3, col = "firebrick", lwd = 2)
legend("topleft", c("Observed", "3-day moving average"), col = c("black", "firebrick"), lwd = 2)
dev.off()

train <- series[1:(n - 4), ]
test  <- series[(n - 3):n, ]
trend_fc <- predict(lm(screen_hours ~ day, data = train), newdata = test)
ses <- HoltWinters(ts(train$screen_hours), beta = FALSE, gamma = FALSE)
ses_fc <- as.numeric(predict(ses, n.ahead = 4))
rmse <- function(actual, forecast) sqrt(mean((actual - forecast)^2))
scores <- c(trend = rmse(test$screen_hours, trend_fc), ses = rmse(test$screen_hours, ses_fc))
cat("Holdout RMSE\n"); print(round(scores, 3))

best <- names(which.min(scores))
cat("Smaller RMSE:", best, "(check on the plot that its pattern is reasonable)\n")
future <- data.frame(day = max(series$day) + 1:3)
if (best == "trend") {
  final <- lm(screen_hours ~ day, data = series)
  print(summary(final))
  forecast <- predict(final, newdata = future, interval = "prediction")
} else {
  final <- HoltWinters(ts(y), beta = FALSE, gamma = FALSE)
  cat("Smoothing constant alpha:", final$a, "\n")
  forecast <- predict(final, n.ahead = 3, prediction.interval = TRUE)
}
cat("Forecast for next 3 days\n")
print(cbind(day = future$day, as.data.frame(forecast)), row.names = FALSE)
}

show("Software")
cat(R.version.string, "\n")
sink()
