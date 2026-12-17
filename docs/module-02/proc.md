# A2.2 — /proc scavenger hunt

Day 3 | 45 minutes | AWS EC2 Ubuntu

All information sources are under /proc; no free, top or lscpu used.

## 1. CPU cores
Commands:
```bash
grep -c '^processor' /proc/cpuinfo
grep -E '^(processor|physical id|core id|cpu cores|siblings)[[:space:]]*:' /proc/cpuinfo
```
Actual output:
```text
2
processor       : 0
physical id     : 0
siblings        : 2
core id         : 0
cpu cores       : 1
processor       : 1
physical id     : 0
siblings        : 2
core id         : 0
cpu cores       : 1
```
Answer: one exposed core, two logical CPUs (vCPUs), both with the same socket/core identifiers. This describes guest topology, not the underlying AWS host.

## 2. Memory
```bash
grep -E '^(MemTotal|MemAvailable):' /proc/meminfo
awk '/^(MemTotal|MemAvailable):/ {printf "%s %.2f GiB\n", $1, $2/1024/1024}' /proc/meminfo
```
Actual output:
```text
MemTotal:        7962816 kB
MemAvailable:    7400228 kB
MemTotal: 7.59 GiB
MemAvailable: 7.06 GiB
```
Answer: 7.59 GiB total, 7.06 GiB available (approximately 92.93% available). MemAvailable estimates memory available for new applications without swapping.

## 3. Uptime
```bash
cat /proc/uptime
awk '{printf "Uptime: %.4f hours\n", $1/3600}' /proc/uptime
```
Actual output:
```text
1656.56 3283.17
Uptime: 0.4621 hours
```
Answer: 0.4621 hours (approximately 27 minutes 44 seconds) at the later measurement. Initial uptime 1656.56/3600 = 0.4602 hours. Difference reflects elapsed time between commands. Second raw value is cumulative CPU idle time.

## 4. Shell information
```bash
echo "Shell PID: $$"
grep -E '^(Name|Pid|VmRSS|Threads):' /proc/$$/status
readlink /proc/$$/cwd
```
Actual output:
```text
Shell PID: 1418
Name:   bash
Pid:    1418
VmRSS:      6000 kB
Threads:        1
/home/ubuntu
```
Answer: bash PID 1418, resident memory 6000 kB (5.86 MiB), one thread, working directory /home/ubuntu.

## 5. Open file descriptors
```bash
ls -l /proc/$$/fd
```
Actual output:
```text
total 0
lrwx------ 1 ubuntu ubuntu 64 Dec 17 09:14 0 -> /dev/pts/1
lrwx------ 1 ubuntu ubuntu 64 Dec 17 09:14 1 -> /dev/pts/1
lrwx------ 1 ubuntu ubuntu 64 Dec 17 09:14 2 -> /dev/pts/1
lrwx------ 1 ubuntu ubuntu 64 Dec 17 09:14 255 -> /dev/pts/1
```
Answer: four descriptors, 0 (stdin), 1 (stdout), 2 (stderr), 255 (Bash internal descriptor), all pointing to /dev/pts/1.

## 6. PID 1 command line
Correct commands:
```bash
cat /proc/1/cmdline
tr '\0' ' ' < /proc/1/cmdline
echo
```
Reported output:
```text
/sbin/init
```
Answer: /sbin/init, consistent with A2.1 systemd observation. The cmdline file uses NUL separators; tr replaces them with spaces. The supplied transcript contains a duplicated path (/proc/1/cmdline/1/cmdline), which would not work as written. Corrected command above is recommended for re-verification; reported output is not claimed as independently verified.

## Status
Q1–Q5 verified from learner-supplied execution evidence. Q6 answer reported and consistent with A2.1; corrected /proc command execution pending confirmation. No invented machine results.
