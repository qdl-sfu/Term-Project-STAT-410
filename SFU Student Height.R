# SFU Burnaby student height survey
# data

d <- read.csv("height_data.csv")      # ID, Session, Date, Start, Site, Sex, Height_cm
y <- d$Height_cm; n <- nrow(d)
stopifnot(n == 70, all(d$Sex %in% c("F", "M")))

# ---- 1. Planning (before data collection) ---------------------------------
sigma <- 9
planned <- data.frame(n = c(60, 70, 80), MOE = round(1.96 * sigma / sqrt(c(60, 70, 80)), 2))
print(planned)                                   # 2.28, 2.11, 1.97

M <- 14 * 4 * 4                                  # frame: weekdays x start times x sites = 224
m <- 8                                           # sessions drawn
per_min <- 38 / 15                               # 15-minute pilot
per_session <- per_min * 40                      # about 101
k <- floor(per_session * m / 90)                 # interval for about 90 approaches
cat("frame", M, "| per session", round(per_session), "| total", round(per_session * m),
    "| k =", k, "\n")

# ---- 2. Response ------------------------------------------------------------
approached <- 88; refused <- 18
cat("refusal rate", round(refused / approached, 3),
    "| response rate", round(1 - refused / approached, 3), "\n")

# ---- 3. Descriptive statistics ----------------------------------------------
grp <- do.call(rbind, lapply(split(y, d$Sex), function(v)
  data.frame(n = length(v), mean = mean(v), sd = sd(v), var = var(v), min = min(v), max = max(v))))
print(round(grp, 2))
cat("overall mean", mean(y), "| sd", round(sd(y), 2), "| var", round(var(y), 2), "\n")

ss_total   <- sum((y - mean(y))^2)
ss_between <- sum(grp$n * (grp$mean - mean(y))^2)
cat("R^2 =", round(ss_between / ss_total, 3), "(",
    round(ss_between, 2), "/", round(ss_total, 2), ")\n")
stopifnot(abs(ss_between / ss_total - summary(lm(y ~ d$Sex))$r.squared) < 1e-9)

sess <- aggregate(Height_cm ~ Session, d, function(v) c(n = length(v), mean = mean(v)))
print(sess)

# ---- 4. Post-stratified estimate -------------------------------------------
N <- c(F = 2544, M = 2420)                       # Graph ST-12 (99 'not reported' excluded)
W <- N / sum(N)
ybar <- grp$mean; names(ybar) <- rownames(grp)
s2   <- grp$var;  names(s2)   <- rownames(grp)
nh   <- grp$n;    names(nh)   <- rownames(grp)

y_ps <- sum(W * ybar[names(W)])
V_ps <- sum(W * s2[names(W)]) / n + sum((1 - W) * s2[names(W)]) / n^2   # unconditional
V_cond <- sum(W^2 * s2[names(W)] / nh[names(W)])                         # check
se_ps <- sqrt(V_ps)
tcrit <- qt(0.975, n - 2)
cat("weights", round(W, 4), "\n")
cat("post-stratified mean", round(y_ps, 2), "| SE", round(se_ps, 4),
    "| conditional SE", round(sqrt(V_cond), 4), "\n")
cat("95% CI", round(y_ps + c(-1, 1) * tcrit * se_ps, 2), "| t =", round(tcrit, 4), "\n")

# ---- 5. Unweighted SRS and design effect -----------------------------------
V_srs <- var(y) / n
cat("SRS SE", round(sqrt(V_srs), 2), "| 95% CI",
    round(mean(y) + c(-1, 1) * qt(0.975, n - 1) * sqrt(V_srs), 2), "\n")
deff <- V_ps / V_srs
cat("DEFF", round(deff, 3), "| variance reduction", round((1 - deff) * 100, 1),
    "% | equivalent n", round(n / deff), "\n")

# ---- 6. Session (cluster) checks -------------------------------------------
fpc <- 1 - m / M
t7  <- qt(0.975, m - 1)

# post-stratified, cluster-robust 
d$z <- W[d$Sex] / nh[d$Sex] * (y - ybar[d$Sex])
e_j <- tapply(d$z, d$Session, sum)
V_pscl <- fpc * m / (m - 1) * sum(e_j^2)
cat("PS cluster SE", round(sqrt(V_pscl), 2), "| CI",
    round(y_ps + c(-1, 1) * t7 * sqrt(V_pscl), 2), "| DEFF vs SRS", round(V_pscl / V_srs, 3), "\n")

# unweighted cluster ratio estimator
tj <- tapply(y, d$Session, sum); nj <- tapply(y, d$Session, length)
nbar <- n / m
V_cl <- fpc / (m * nbar^2) * sum((tj - mean(y) * nj)^2) / (m - 1)
cat("unweighted cluster SE", round(sqrt(V_cl), 2), "| CI",
    round(mean(y) + c(-1, 1) * t7 * sqrt(V_cl), 2), "\n")

# ---- 7. Bias illustrations (hypothetical, not estimated from data) ---------
r <- refused / approached
cat("non-response bias if refusers differ by 3 cm:", round(r * 3, 2), "cm\n")
share_F <- c(0.45, 0.5125, 0.55)
cat("estimate for women's share", share_F, ":",
    round(share_F * ybar["F"] + (1 - share_F) * ybar["M"], 2), "\n")

