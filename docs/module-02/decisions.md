# A2.6 — Stretch: VM or container? Decision memo

Day 5 | 30 minutes | Theoretical assignment

## Workload decisions

| # | Workload | Decision | Reason |
|---|---|---|---|
| 1 | Node.js API scaling from 2 to 30 copies during sales | Container | Containers start quickly and support efficient horizontal scaling without a separate guest OS per replica. |
| 2 | Legacy Windows .NET Framework 3.5 app with GUI admin tool | VM | A Windows VM provides the full OS, legacy framework compatibility and graphical desktop environment required by the application. |
| 3 | Jenkins build agents running 200 short jobs daily | Container | Ephemeral containers provide fast startup, reproducible build environments and efficient resource utilization for short-lived jobs. |
| 4 | Two banks' workloads on the same physical hardware | VM | Separate VMs provide independent guest kernels and stronger isolation boundaries between sensitive workloads belonging to different organizations. |
| 5 | Database needing a specific kernel module and tuned kernel parameters | VM | A VM provides independent control over its guest kernel, allowing specialized kernel modules and system-level tuning. |
| 6 | Kubernetes cluster in AWS | Container inside a VM | Kubernetes runs application containers on EC2 virtual machine worker nodes, combining container orchestration with infrastructure isolation. |

## Decision criteria

| Criteria | VM | Container | Container inside VM |
|---|---|---|---|
| Startup speed | Slower | Fast | Fast once VM is running |
| Resource overhead | Higher | Lower | Moderate |
| Independent kernel | Yes | No | At VM level |
| Isolation boundary | Hypervisor | Shared kernel | Both layers |
| Horizontal scaling | Possible | Efficient | Efficient |
| Legacy OS compatibility | High | Limited by host compatibility | Depends on guest OS |

## Considerations
- Banking: VM isolation alone does not guarantee regulatory compliance; dedicated hardware may be required by security policy.
- Jenkins: untrusted jobs may need additional VM-level isolation.
- AWS Kubernetes: assumes EC2-backed worker nodes, a common EKS deployment architecture.

## Conclusion
Choose containers for fast, repeatable application deployment; VMs for independent kernel or OS requirements and stronger isolation boundaries; and containers inside VMs when both infrastructure isolation and container orchestration are useful.

All six workload decisions include a one-sentence rationale. No practical execution is required. These are architectural recommendations, not measured benchmarks.
