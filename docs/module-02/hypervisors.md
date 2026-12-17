# A2.3 — Hypervisor comparison sheet

Day 4 | 40 minutes | AWS EC2 Ubuntu

## 1. Comparison

| Hypervisor | Type | Vendor/project | Licence | Where used |
|---|---|---|---|---|
| VMware ESXi | 1 | VMware by Broadcom | Limited free edition; paid enterprise editions | Enterprise data centers |
| Hyper-V | 1 | Microsoft | Included with eligible Windows licences | Windows servers, Azure |
| KVM | 1 | Linux kernel project | Free, GPL | Linux servers, OpenStack, clouds |
| Xen | 1 | Xen Project | Free, GPL | Server and cloud virtualization |
| VirtualBox | 2 | Oracle | Free open-source base; separate Extension Pack terms | Desktop labs and testing |
| VMware Workstation Pro | 2 | VMware by Broadcom | Free proprietary, including commercial use | Desktop development and testing |

KVM provides hypervisor functionality within the Linux kernel. Licensing terms can change.

## 2. Cloud hypervisors

Modern AWS EC2 instances generally use the Nitro Hypervisor, built using core KVM technology; older families may use Xen. Azure uses a cloud-optimized Hyper-V-based hypervisor. Both are Type 1 architectures.

References:
- https://aws.amazon.com/ec2/faqs/
- https://learn.microsoft.com/en-us/azure/security/fundamentals/hypervisor
- https://www.virtualbox.org/wiki/Licensing_FAQ

## 3. Practical execution

Commands and actual learner-supplied output:

```bash
lscpu | grep -i virt
```
```text
Address sizes:                           46 bits physical, 48 bits virtual
Virtualization type:                     full
```

```bash
lscpu | grep -Ei 'virt|hypervisor'
```
Relevant output excerpt (long CPU flags line omitted; it includes hypervisor):
```text
Address sizes:                           46 bits physical, 48 bits virtual
Hypervisor vendor:                       KVM
Virtualization type:                     full
```

```bash
egrep -c '(vmx|svm)' /proc/cpuinfo
```
```text
0
```

Interpretation: the guest reports full virtualization and KVM as hypervisor vendor, consistent with Nitro but not proof of the exact AWS implementation. Address widths are not installed RAM. The vmx (Intel VT-x) and svm (AMD-V) extensions are not exposed to this guest; hardware-assisted nested virtualization is therefore unavailable in the current configuration. This does not establish whether the physical host supports those extensions. Docker containers share the Linux kernel and do not require these flags.

## 4. Why Type 2 is generally slower

A Type 2 hypervisor runs on top of a host operating system, whereas a Type 1 hypervisor operates directly on the physical hardware. The additional host operating system layer can introduce overhead when accessing CPU, memory, storage and network resources. Type 2 hypervisors also compete with other host applications for system resources. Therefore Type 1 hypervisors generally provide better performance and predictability for enterprise and cloud workloads, although actual performance depends on implementation and workload.

## Status

All four questions answered; Q3 verified using actual learner-supplied EC2 outputs. The long flags line is summarized rather than reproduced. Exact EC2 instance family and physical host configuration were not independently verified.
