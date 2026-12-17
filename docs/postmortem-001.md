# A1.5 — Blameless Postmortem: INC-001

Day 2 | 30 minutes | Deliverable: docs/postmortem-001.md

## Incident overview and summary

**Application:** ShopFast | **Day:** Friday | **Status:** Resolved  
**Start:** 18:05 | **Restored:** 20:15 | **Downtime:** 130 minutes (2 hours 10 minutes)

At 18:05, Ops deployed a new ZIP package to production. The application failed to start because a required configuration file was missing. At 20:15, an engineer retrieved the previous working ZIP from email and restored service.

## Impact

The website was unavailable for 130 minutes, preventing customers from accessing it and potentially affecting sales. Engineering time was needed for recovery. Exact customer counts and financial losses are unknown.

## Timeline

| Time | Event |
|---|---|
| 18:05 | New ZIP deployed; application failed to start. |
| 18:05–20:15 | Service remained unavailable during recovery. |
| 20:15 | Previous working ZIP retrieved from email and restored; service recovered. |

## Root cause

The immediate cause was a missing required configuration file. Contributing process weaknesses include manual ZIP-based deployment, ineffective pre-deployment configuration validation, and dependence on email to retrieve rollback artifacts. The incident highlights system and process weaknesses rather than individual fault.

## What went well

- The previous working package was recoverable.
- The engineer successfully restored service using a known-good version.
- The incident exposed opportunities to improve deployment and recovery reliability.

## Corrective action items

| Action | Proposed owner | Priority | Proposed deadline |
|---|---|---|---|
| Automate build and deployment using CI/CD | DevOps Engineer | High | Within 2 weeks |
| Validate required configuration before deployment | Development Team | High | Within 1 week |
| Store versioned deployment artifacts in a registry | DevOps Engineer | High | Within 1 week |
| Implement automated rollback | Operations Team | High | Within 2 weeks |
| Configure application health checks and alerts | Operations Team | High | Within 1 week |
| Document and test recovery procedures | Operations Team | Medium | Within 2 weeks |

## DORA connection and conclusion

Incident recovery time = 20:15 − 18:05 = 130 minutes. The [Project 1 target](../README.md) is less than 60 minutes. This incident exceeds the threshold by 70 minutes (Miss). A single incident duration is not a multi-incident mean.

Automated configuration validation, versioned artifacts, health checks and rollback can reduce deployment failures and recovery time. The objective is to improve the system, not assign blame.

**Notes:** Owners and deadlines are proposed, not confirmed assignments. No customer counts, financial losses or intermediate timestamps are assumed. This is a theoretical documentation exercise; no EC2 execution is required.
