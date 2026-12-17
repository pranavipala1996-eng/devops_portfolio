# A1.3 — Calculate DORA metrics from a deploy log

Day 2 | 40 minutes | Deliverable: docs/dora.md

## Assignment and working

ShopFast's first two pipeline weeks cover 10 working days. Calculate four DORA metrics, compare Project 1 targets, suggest a fix and explain the median.

| Deploy | Commit | Production | Result | Restored | Lead time (h) |
|---|---|---|---|---|---:|
| 1 | W1 Mon 09:00 | W1 Mon 15:00 | OK | — | 6 |
| 2 | W1 Mon 11:00 | W1 Tue 10:00 | OK | — | 23 |
| 3 | W1 Tue 14:00 | W1 Wed 11:00 | Failed | Wed 11:40 | 21 |
| 4 | W1 Thu 10:00 | W1 Thu 16:00 | OK | — | 6 |
| 5 | W1 Fri 09:00 | W2 Mon 10:00 | OK | — | 73 |
| 6 | W2 Tue 13:00 | W2 Wed 09:00 | Failed | Wed 11:00 | 20 |
| 7 | W2 Wed 15:00 | W2 Thu 11:00 | OK | — | 20 |
| 8 | W2 Thu 09:00 | W2 Fri 14:00 | OK | — | 29 |

- Deployment frequency: 8 / 10 = 0.8 per working day = 4/week.
- Mean lead time: (6 + 23 + 21 + 6 + 73 + 20 + 20 + 29) / 8 = 198 / 8 = 24.75 hours.
- Median lead time: sorted values 6, 6, 20, 20, 21, 23, 29, 73; (20 + 21) / 2 = 20.5 hours.
- Change failure rate: 2 / 8 × 100 = 25%.
- Mean recovery time: (40 + 120) / 2 = 80 minutes.

Assumptions: all production attempts count; elapsed calendar hours include weekends; failure begins at deployment. Successful-only frequency would be 0.6/day and successful-only lead time mean 26.17 hours, median 21.5 hours.

## Project 1 targets

Source: [Project 1 README](../README.md).

| Metric | Actual | Target | Status | Reason |
|---|---|---|---|---|
| Deployment frequency | 0.8/day | 1/day | Miss | Only 8 deployments in 10 working days; below the target rate. |
| Median lead time | 20.5 h | <24 h | Pass | Typical lead time is below 24 hours. |
| Mean lead time | 24.75 h | <24 h | Miss | The 73-hour weekend deployment raises the average above the target. |
| Change failure rate | 25% | <15% | Miss | 2 of 8 deployments failed, exceeding the acceptable failure rate. |
| Recovery time | 80 min | <60 min | Miss | Average recovery exceeds the target by 20 minutes. |

**Status meaning:** Pass means the metric meets the Project 1 target; Miss means it does not. A missed target indicates a pipeline improvement opportunity, not a failed assignment.

Multiple metrics miss the targets. The lead-time target does not specify mean or median, so both are compared. Deployment rework rate cannot be inferred from this log.

Suggested fix: mandatory automated integration and smoke tests before production deployment to reduce change failures. Smaller daily deployments and automated rollback can also improve frequency and recovery.

The median better represents typical lead time because the 73-hour weekend deployment pulls the mean upward.

## Practical verification on AWS EC2 (Ubuntu)

Connect to EC2, then run the following commands. All practical instructions are kept in this Markdown file; generated lab files are local until committed.

```bash
sudo apt update
sudo apt install -y python3
mkdir -p ~/dora-lab
cd ~/dora-lab
cat > deploy-log.csv <<'CSV'
deploy,commit,deployed,result,restored
1,2026-12-07 09:00,2026-12-07 15:00,OK,
2,2026-12-07 11:00,2026-12-08 10:00,OK,
3,2026-12-08 14:00,2026-12-09 11:00,Failed,2026-12-09 11:40
4,2026-12-10 10:00,2026-12-10 16:00,OK,
5,2026-12-11 09:00,2026-12-14 10:00,OK,
6,2026-12-15 13:00,2026-12-16 09:00,Failed,2026-12-16 11:00
7,2026-12-16 15:00,2026-12-17 11:00,OK,
8,2026-12-17 09:00,2026-12-18 14:00,OK,
CSV
cat > calculate_dora.py <<'PY'
import csv
from datetime import datetime
from statistics import mean, median

with open("deploy-log.csv", newline="") as file:
    rows = list(csv.DictReader(file))

lead, recovery = [], []
for row in rows:
    commit = datetime.fromisoformat(row["commit"])
    deployed = datetime.fromisoformat(row["deployed"])
    hours = (deployed - commit).total_seconds() / 3600
    lead.append(hours)
    print(f"Deploy {row['deploy']}: {hours:.2f} hours")
    if row["result"] == "Failed":
        restored = datetime.fromisoformat(row["restored"])
        recovery.append((restored - deployed).total_seconds() / 60)

total = len(rows)
print(f"Deployment frequency: {total / 10:.2f}/day")
print(f"Mean lead time: {mean(lead):.2f} hours")
print(f"Median lead time: {median(lead):.2f} hours")
print(f"Change failure rate: {len(recovery) / total * 100:.2f}%")
print(f"Mean recovery time: {mean(recovery):.2f} minutes" if recovery else "Mean recovery time: N/A")
PY
set -o pipefail
python3 calculate_dora.py | tee dora-output.txt
```

The dates are illustrative calendar dates matching the supplied weekdays, not actual deployment records.

### Expected output (not executed evidence)

```text
Deploy 1: 6.00 hours
Deploy 2: 23.00 hours
Deploy 3: 21.00 hours
Deploy 4: 6.00 hours
Deploy 5: 73.00 hours
Deploy 6: 20.00 hours
Deploy 7: 20.00 hours
Deploy 8: 29.00 hours
Deployment frequency: 0.80/day
Mean lead time: 24.75 hours
Median lead time: 20.50 hours
Change failure rate: 25.00%
Mean recovery time: 80.00 minutes
```

## Practical evidence and status

Calculation exercise completed. EC2 execution pending. Run the commands above and append the actual output from dora-output.txt to this document after verifying it. This is a log-based simulation, not a live production measurement.

## A1.4 — Classify six pipelines

Day 2 | 20 minutes | Deliverable: docs/dora.md

Classify each pipeline and give one sentence of reasoning.

| No. | Scenario | Answer | Reason |
|---|---|---|---|
| 1 | Every push builds and runs unit tests; releases are copied from a developer's laptop. | CI only | Every push automatically builds and runs unit tests, but deployment is performed manually from a developer's laptop. |
| 2 | Every merge to main deploys to staging; a release manager approves production. | Continuous Delivery | Deployment to staging is automated, but production deployment requires manual approval. |
| 3 | Every merge to main that passes tests goes straight to production behind feature flags. | Continuous Deployment | Every change that passes tests is automatically deployed to production without manual approval. |
| 4 | A build of main runs every night at 2 a.m. | Not really CI | Running a nightly build alone does not provide continuous feedback on code changes. |
| 5 | Developers work on six-week feature branches; CI runs on each branch. | Not really CI | Six-week feature branches prevent frequent integration into main, even though branch builds are automated. |
| 6 | A mobile pipeline builds, signs and uploads the app to store review; the product manager presses Release. | Continuous Delivery | Building, signing and uploading are automated, but final release requires a manual decision. |

Assumptions: classification is based on the stated practices; delivery pipelines are assumed to have adequate validation. Feature flags separate deployment from feature exposure.

Status: completed theoretical exercise; no EC2 execution required.
