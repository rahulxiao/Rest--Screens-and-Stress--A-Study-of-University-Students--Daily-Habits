## Audits a Google Forms CSV export WITHOUT changing it. Flags, never deletes.
## Usage (from the output folder):  Rscript data_quality_audit.R <export.csv> [verified_timestamps.txt]
## Writes output/data_quality.txt, output/quality.tsv and output/row_flags.csv.
## verified_timestamps.txt: one original Timestamp string per line for responses you have confirmed with the person.

args <- commandArgs(TRUE)
csv <- if (length(args) >= 1) args[1] else "google_form_responses.csv"
verified_file <- if (length(args) >= 2) args[2] else NA
form_created <- as.POSIXct("2026-12-16 03:02:00", tz = "UTC")   # questions finished (Apps Script log, local time)

dir.create("output", showWarnings = FALSE)
form <- read.csv(csv, check.names = FALSE, strip.white = TRUE, colClasses = "character")
form <- form[rowSums(form != "" & !is.na(form)) > 0, ]
stopifnot("export has 16 columns" = ncol(form) == 16, nrow(form) > 0)

# Google writes either "12/16/2026 0:59:39" or "2026/12/12 12:59:39 am GMT+6"; both are read as local time.
parse_time <- function(x) {
  x <- sub(" GMT[+-][0-9]+$", "", x)
  t <- as.POSIXct(x, format = "%m/%d/%Y %H:%M:%S", tz = "UTC")
  t2 <- as.POSIXct(x, format = "%Y/%m/%d %I:%M:%S %p", tz = "UTC")
  ifelse(is.na(t), t2, t) |> as.POSIXct(tz = "UTC")
}
time <- parse_time(form[[1]])
stopifnot("unreadable timestamps" = !anyNA(time))

answers <- apply(form[-1], 1, paste, collapse = "|")
dup_size <- as.integer(table(answers)[answers])

ord <- order(time); gaps <- rep(NA_real_, nrow(form))
gaps[ord[-1]] <- as.numeric(diff(time[ord]), units = "secs")        # gap before each response
# rows inside a run of >= 4 near-equal consecutive gaps (within 2 s): clockwork timing
g <- gaps[ord][-1]; close <- abs(diff(g)) <= 2
in_run_sorted <- rep(FALSE, nrow(form))
r <- rle(close); end <- cumsum(r$lengths); start <- end - r$lengths + 1
for (k in which(r$values & r$lengths >= 3)) in_run_sorted[start[k]:(end[k] + 2)] <- TRUE
steady <- logical(nrow(form)); steady[ord] <- in_run_sorted[seq_len(nrow(form))]

verified <- if (!is.na(verified_file) && file.exists(verified_file)) form[[1]] %in% trimws(readLines(verified_file)) else rep(FALSE, nrow(form))
before_form <- time < form_created
class <- ifelse(verified, "verified",
         ifelse(steady | dup_size >= 3, "likely_automated",
         ifelse(before_form, "unverified_impossible_date", "unverified")))

flags <- data.frame(row = seq_len(nrow(form)), timestamp = form[[1]], consent = form[[2]],
                    gap_before_s = gaps, identical_rows = dup_size, clockwork_gap_run = steady,
                    before_form_existed = before_form, class = class)
write.csv(flags, "output/row_flags.csv", row.names = FALSE)

q <- c(responses = nrow(form), consent_no = sum(form[[2]] == "No"),
       duplicate_rows = sum(dup_size > 1) - length(unique(answers[dup_size > 1])),
       largest_duplicate_group = max(dup_size),
       steady_gap_run = sum(steady), median_gap_seconds = round(median(gaps, na.rm = TRUE)),
       before_form_existed = sum(before_form), out_of_order = sum(diff(time) < 0),
       verified = sum(verified), likely_automated = sum(class == "likely_automated"),
       unverified = sum(class %in% c("unverified", "unverified_impossible_date")))
write.table(data.frame(key = names(q), value = unname(q)), "output/quality.tsv",
            sep = "\t", row.names = FALSE, quote = FALSE)

sink("output/data_quality.txt")
cat("DATA QUALITY AUDIT of", basename(csv), "(read-only: nothing removed or changed)\n\n")
print(q)
cat("\nGaps between consecutive submissions (seconds, in time order):\n"); print(gaps[ord][-1])
cat("\nClass counts:\n"); print(table(class))
cat("\nrow_flags.csv lists every response with its flags.\n",
    "'verified' = listed in verified_timestamps.txt (confirmed with the respondent).\n",
    "'likely_automated' = inside a clockwork-gap run or one of 3+ identical rows.\n",
    "'unverified' = no timing or duplicate flag, but nobody has confirmed it.\n", sep = "")
sink()
cat(readLines("output/data_quality.txt"), sep = "\n")
