# ShopFast – DevOps Transformation

## 1. Scenario

ShopFast has 4 developers and 2 operations engineers. Every two weeks, a developer creates a ZIP file and emails it to the operations team. The team manually copies the files to the server and restarts the application on Friday evening. One in three releases fails, and rollback requires finding an older ZIP file in email.

## 2. Current Process (As-Is)

![Current process drawn in Excalidraw](diagrams/current-process.png)

### Problems

- Manual deployment is slow and prone to human error.
- Releases happen only once every two weeks.
- One in three releases fails.
- There is no automated testing step in the current process.
- Rollback is difficult because old ZIP files must be found in email.
- Restarting the application can cause downtime.

## 3. Proposed Process (To-Be)

![Proposed process drawn in Excalidraw](diagrams/proposed-process.png)

Developers push code to GitHub and use pull requests for code review. GitHub Actions automates build and testing. After successful tests, a Docker image is built and stored in a container registry. Kubernetes deploys the image, and Prometheus and Grafana help monitor the application.

## 4. Tools Used in the Proposed Design

| Tool | Purpose |
|---|---|
| Git and GitHub | Store and manage source code |
| GitHub Pull Requests | Review code changes |
| GitHub Actions | Automate build and testing |
| Docker | Package the application as an image |
| GitHub Container Registry (GHCR) | Store versioned Docker images |
| Kubernetes | Deploy and manage the application |
| Prometheus | Collect monitoring metrics |
| Grafana | Display monitoring dashboards |
| Excalidraw | Draw process diagrams |

## 5. DORA Metrics and Targets

| Metric | Current | Proposed target |
|---|---|---|
| Deployment frequency | Once every two weeks | Once per day |
| Lead time for changes | Not measured | Less than 1 day |
| Change failure rate | About 33% | Less than 15% |
| Failed deployment recovery time | Not measured | Less than 1 hour |
| Deployment rework rate | Not measured | Measure and reduce over time |

These are proposed targets for the first 90 days, not achieved results.

## 6. Expected Improvements

- Faster and more consistent deployments.
- Automated testing before deployment.
- Fewer release failures.
- Easier rollback using a previous known-good image version.
- Better visibility into application health.

## 7. Conclusion

The proposed DevOps process replaces manual ZIP-based releases with an automated CI/CD pipeline. This project documents the design; implementation and measurement are future steps.
