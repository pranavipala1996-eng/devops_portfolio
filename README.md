# ShopFast – DevOps CI/CD Transformation

<p>
  <img src="https://img.shields.io/badge/Project-DevOps-blue" alt="Project: DevOps" />
  <img src="https://img.shields.io/badge/Status-Architecture%20Design-orange" alt="Status: Architecture Design" />
  <img src="https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-green" alt="CI/CD: GitHub Actions" />
  <img src="https://img.shields.io/badge/Platform-Kubernetes-blue" alt="Platform: Kubernetes" />
</p>

## 1. Project overview

ShopFast is a fictional e-commerce company with four developers and two Operations engineers.

The company currently follows a manual software release process. Developers package application code into ZIP files and email them to Ops every two weeks. Ops manually copy the files to production servers and restart services, usually on Friday evenings.

Approximately one out of every three releases fails.

This project proposes a DevOps transformation using automated CI/CD, containerization, Kubernetes, Infrastructure as Code, and continuous monitoring.

### Business objectives

- Automate application build and deployment.
- Reduce production deployment failures.
- Improve release frequency.
- Reduce deployment and recovery time.
- Establish collaboration between Development and Operations.
- Implement reliable rollback mechanisms.

## 2. Existing process (As-Is)

```text
Developer writes code
        |
        v
Developer creates ZIP file
        |
        v
ZIP sent through email
        |
        v
Ops downloads ZIP
        |
        v
Manual server file copy
        |
        v
Manual service restart
        |
        v
Production release
        |
        v
Failure?
   /       \
 Yes        No
  |          |
Find old     Release
ZIP in       completed
email
  |
Manual rollback
```

### Problems identified

| Category | Existing problem |
|---|---|
| Source control | No standardized release traceability |
| Collaboration | Email-based handoffs |
| Build | Manual packaging |
| Testing | No automated testing gates |
| Deployment | Manual server operations |
| Frequency | Releases only every two weeks |
| Reliability | Approximately 33% release failure rate |
| Rollback | Searching old email attachments |
| Security | No standardized secrets-management process |
| Monitoring | No automated deployment health checks |
| Accountability | Limited release auditability |
| Availability | Risk of production downtime |

## 3. Proposed DevOps architecture (To-Be)

```text
       Developers
            |
            v
     GitHub Repository
            |
            v
     Pull Request Review
            |
            v
      GitHub Actions
            |
     +------+------+
     |             |
     v             v
   Build         Testing
     |             |
     +------+------+
            |
            v
      Security Scan
            |
            v
      Docker Build
            |
            v
       GHCR Registry
            |
            v
    Kubernetes Staging
            |
            v
   Integration / Smoke Tests
            |
            v
    Production Approval
            |
            v
   Kubernetes Production
            |
            v
   Prometheus + Grafana
            |
            v
     Alerts / Rollback
```

## 4. Technology stack

| Stage | Technology | Purpose |
|---|---|---|
| Source control | Git, GitHub | Version control |
| Code review | GitHub Pull Requests | Peer review |
| CI/CD | GitHub Actions | Pipeline automation |
| Build | Docker | Containerization |
| Testing | Pytest / JUnit (as applicable) | Automated tests |
| Security scanning | Trivy | Image vulnerability scanning |
| Secret scanning | Gitleaks | Detect exposed secrets |
| Registry | GitHub Container Registry (GHCR) | Store container images |
| Orchestration | Kubernetes | Container management |
| Local Kubernetes | KIND | Local cluster development |
| Packaging | Helm | Kubernetes application deployment |
| Infrastructure | Terraform | Infrastructure as Code |
| Monitoring | Prometheus | Metrics collection |
| Visualization | Grafana | Monitoring dashboards |

## 5. CI/CD pipeline stages

### Stage 1: Source control

- Developers work on feature branches.
- Changes are pushed to GitHub.
- Pull requests are created.
- Code reviews are required.
- Protect the main branch with appropriate rules.

### Stage 2: Continuous integration

GitHub Actions automatically:

- Checks out the source code.
- Installs application dependencies.
- Runs unit tests.
- Performs code-quality checks.
- Scans for exposed secrets.
- Scans dependencies and container images.

Failed quality gates prevent promotion to deployment.

### Stage 3: Docker build

- Build a Docker image.
- Tag the image with the Git commit SHA.
- Avoid mutable production tags such as `latest`.
- Publish the image to GHCR.
- Record the image digest for traceability.

### Stage 4: Staging deployment

- Deploy the image to Kubernetes staging.
- Use Helm charts.
- Run integration tests.
- Run smoke tests.
- Verify application health.

### Stage 5: Production deployment

- Require approval during initial adoption.
- Deploy the exact image digest tested in staging.
- Monitor application health.
- Introduce progressive rollout strategies as the platform matures.

### Stage 6: Rollback

If deployment fails:

- Detect failed health checks.
- Stop further rollout.
- Restore the previous known-good image digest.
- Verify application availability.
- Record the incident and its cause.

**Rollback principle:** Redeploy the exact previously deployed image digest. Do not rebuild an old release from source during an incident.

## 6. DORA metrics and targets

The following are proposed 90-day targets, not measured results. The current baseline is based only on the scenario; metrics not supplied by the scenario must first be measured.

| Metric | Initial baseline | 90-day target |
|---|---|---|
| Deployment frequency | One deployment every two weeks | At least one successful production deployment per business day |
| Lead time for changes | Not measured | Less than one day from commit to production |
| Change failure rate | Approximately 33% | Less than 15% |
| Failed deployment recovery time | Not measured | Less than one hour |
| Deployment rework rate | Not measured | Establish baseline in month one and reduce it by month three |

### Measurement approach

1. Record production deployment timestamps.
2. Track commit timestamps and deployment timestamps.
3. Record failed deployments and production incidents.
4. Track recovery start and service-restoration times.
5. Record unplanned corrective deployments.

Review metrics monthly. Define the measurement window and incident criteria consistently before comparing results.

## 7. Security and reliability

- Use GitHub Actions secrets and protected environments.
- Prefer short-lived credentials and OIDC federation where supported.
- Never commit passwords, tokens, or private keys.
- Scan Docker images with Trivy.
- Apply least-privilege Kubernetes RBAC.
- Set resource requests and limits.
- Configure readiness and liveness probes.
- Keep versioned deployment artifacts.
- Test rollback procedures regularly.
- Pin third-party CI actions to reviewed immutable commit SHAs.

## 8. Expected business benefits

| Before | Target state |
|---|---|
| Email-based code delivery | Git-based collaboration |
| Manual packaging | Automated Docker builds |
| Manual deployments | Automated CI/CD |
| Biweekly releases | Daily deployment target |
| Approximately 33% failure rate | Under 15% target |
| Manual ZIP recovery | Versioned image rollback |
| Limited visibility | Monitoring and alerts |

These are intended improvements; results must be validated using production measurements.

## 9. Implementation roadmap

| Phase | Work | Expected outcome |
|---|---|---|
| 1 | GitHub repository and branching strategy | Source control foundation |
| 2 | Dockerize application | Consistent builds |
| 3 | GitHub Actions CI pipeline | Automated testing |
| 4 | GHCR integration | Image management |
| 5 | KIND and Helm deployment | Local Kubernetes delivery |
| 6 | Staging and production workflow | Controlled releases |
| 7 | Monitoring and rollback | Operational reliability |
| 8 | DORA measurement | Continuous improvement |

## 10. Project success criteria

- [ ] Source code maintained in GitHub.
- [ ] Automated CI pipeline implemented.
- [ ] Docker image built successfully.
- [ ] Image published to GHCR.
- [ ] Kubernetes cluster created.
- [ ] Application deployed using Helm.
- [ ] Automated smoke tests implemented.
- [ ] Rollback demonstrated successfully.
- [ ] Prometheus and Grafana integrated.
- [ ] DORA metrics documented and measured.

## 11. Suggested repository structure

This repository is the home for the complete DevOps portfolio. Keep this root README as the portfolio landing page and add each project in its own numbered directory.

```text
devops_portfolio/
|
+-- README.md
|
+-- 01-shopfast-cicd/
|   +-- README.md
|   +-- diagrams/
|   +-- docker/
|   +-- kubernetes/
|   +-- helm/
|   +-- terraform/
|   +-- .github/
|       +-- workflows/
|
+-- 02-containerization/
|
+-- 03-kubernetes/
|
+-- 04-monitoring/
|
+-- 05-infrastructure-as-code/
```

## 12. Conclusion

The ShopFast DevOps transformation replaces a manual, error-prone release process with an automated and measurable software delivery pipeline.

By implementing GitHub Actions, Docker, Kubernetes, Helm, and monitoring tools, ShopFast can improve deployment reliability, reduce recovery time, increase release frequency, and establish a collaborative DevOps culture.

**Project goal:** Move from manual biweekly releases to reliable, automated daily software delivery.

---

*DevOps Portfolio – Project 01: ShopFast CI/CD Transformation*
