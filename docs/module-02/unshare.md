# A2.4 — Build a container by hand with unshare

Day 5 | 30 minutes | AWS EC2 Ubuntu

## 1. PID namespace

```bash
ps -p 1 -o pid,comm,args
ps -e --no-headers | wc -l
sudo unshare --pid --fork --mount-proc bash
# Inside namespace:
ps aux
echo "My PID: $$"
ps -p 1 -o pid,ppid,comm,args
exit
```

Actual host output:
```text
PID COMMAND         COMMAND
1   systemd         /sbin/init
162
```
Actual namespace output:
```text
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
root           1  0.0  0.0   8012  4400 pts/0    S    09:21   0:00 bash
root           8  0.0  0.0  11332  4564 pts/0    R+   09:22   0:00 ps aux
My PID: 1
PID    PPID COMMAND         COMMAND
1      0    bash            bash
exit
```
Answer: host snapshot counted 162 processes; namespace snapshot showed two, bash (PID 1) and ps (PID 8). Earlier short-lived processes may explain the PID gap. --mount-proc implicitly creates a mount namespace and mounts proc for the new PID namespace.

## 2. UTS namespace

```bash
hostname
sudo unshare --uts bash
# Inside namespace:
hostname
hostname demo-container
hostname
exit
# Back on host:
hostname
```
Actual output in order:
```text
ip-172-31-36-212
ip-172-31-36-212
demo-container
exit
ip-172-31-36-212
```
Answer: hostname changed only inside the UTS namespace; host hostname unchanged.

## 3. Network namespace

```bash
ip a
sudo unshare --net bash
# Inside namespace:
ip a
exit
```
Actual host output excerpt (MAC addresses, IPv6 and lease details omitted):
```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    inet 127.0.0.1/8 scope host lo
2: enp39s0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 9001 qdisc mq state UP group default qlen 1000
    inet 172.31.36.212/20 metric 100 brd 172.31.47.255 scope global dynamic enp39s0
3: docker0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc noqueue state DOWN group default
    inet 172.17.0.1/16 brd 172.17.255.255 scope global docker0
```
Actual namespace output:
```text
1: lo: <LOOPBACK> mtu 65536 qdisc noop state DOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
exit
```
Answer: only loopback exists, down and without an assigned IP address. Host NIC and Docker bridge are not visible. All three namespace shells were exited.

## 4. Docker namespaces and cgroups

| Namespace | Purpose | Created here |
|---|---|---|
| PID | Process IDs | Yes |
| UTS | Hostname/domain name | Yes |
| Network | Network stack | Yes |
| Mount | Mount visibility | Yes, implicitly via --mount-proc |
| IPC | Shared memory/message queues | No |
| User | UID/GID mapping | No |
| Cgroup | Cgroup hierarchy visibility | No |
| Time | Certain clock offsets | No |

Docker normally adds IPC isolation and uses a mount namespace with a container filesystem. User namespaces are configurable (including rootless Docker); private cgroup namespaces are typically default with cgroup v2, depending on configuration. Time namespaces are not normally created by default.

Cgroups provide resource accounting and controls for CPU, memory, block I/O and task counts. Example Docker options: --cpus=1, --memory=512m, --pids-limit=100, --device-read-bps (requires device and rate). These are illustrative, not executed. Namespaces isolate visibility; cgroups manage resource consumption. Docker adds filesystem layers, security controls, networking and lifecycle management.

## Status

Q1–Q3 verified from actual learner-supplied EC2 output; Q4 theoretical answer completed. Host network output excerpted as noted. No cgroup limits were applied or tested; not required by assignment. No invented execution results.
