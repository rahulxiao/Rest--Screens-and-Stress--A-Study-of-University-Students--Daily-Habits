## Turns the Google Form download into survey_data.csv for analysis.R.
## Save the download as google_form_responses.csv next to this file, then click Source.
## The download itself is never changed: it is your untouched raw backup.

form <- read.csv("google_form_responses.csv", check.names = FALSE, strip.white = TRUE)
# expected order: Timestamp, consent, gender, sleep, screen, exercise, 10 stress items
stopifnot(ncol(form) == 16, nrow(form) > 0)
if (file.exists("survey_data.csv") && nrow(read.csv("survey_data.csv")) > 0)
  stop("survey_data.csv already has data. Rename or delete it first.")

agreed <- form[[2]] == "Yes"
cat("Responses:", nrow(form), "| without consent (left out):", sum(!agreed), "\n")
form <- form[agreed, ]

# Range answers become the range midpoint. Keep these labels identical to create_google_form.gs.
sleep_bands    <- c("Under 4" = 3.5, "4 to under 5" = 4.5, "5 to under 6" = 5.5, "6 to under 7" = 6.5,
                    "7 to under 8" = 7.5, "8 to under 9" = 8.5, "9 or more" = 9.5)
screen_bands   <- c("Under 2" = 1, "2 to under 4" = 3, "4 to under 6" = 5, "6 to under 8" = 7,
                    "8 to under 10" = 9, "10 to under 12" = 11, "12 or more" = 13)
exercise_bands <- c("0 (none)" = 0, "Under 1" = 0.5, "1 to under 2" = 1.5, "2 to under 3" = 2.5,
                    "3 to under 4" = 3.5, "4 to under 6" = 5, "6 to under 8" = 7, "8 or more" = 9)
to_hours <- function(x, bands) {
  stopifnot(all(x %in% c(names(bands), "", NA)))   # a renamed option stops here
  unname(bands[x])
}
scale <- c("Never", "Almost never", "Sometimes", "Fairly often", "Very often")
items <- sapply(form[7:16], function(x) {
  stopifnot(all(x %in% c(scale, "", NA)))   # a changed answer option stops here
  match(x, scale) - 1
})
colnames(items) <- paste0("pss", 1:10)

out <- data.frame(participant_id = seq_len(nrow(form)), gender = form[[3]], items,
                  sleep_hours = to_hours(form[[4]], sleep_bands),
                  screen_time = to_hours(form[[5]], screen_bands),
                  exercise_hours = to_hours(form[[6]], exercise_bands))
write.csv(out, "survey_data.csv", row.names = FALSE)
cat("Wrote", nrow(out), "rows to survey_data.csv\n")
