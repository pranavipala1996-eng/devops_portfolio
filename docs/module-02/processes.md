# A2.1 — Process and thread exploration
Day 3 | 60 minutes | AWS EC2 Ubuntu

## 1. PID 1
Command: `ps -p 1 -o pid,ppid,comm,args`
```text
PID PPID COMMAND COMMAND
1 0 systemd /sbin/init
```
PID 1 is systemd, the system and service manager. Verified.

## 2. Shell ancestry
Commands: `sudo apt install -y psmisc`, `echo "My shell PID: $$"`, `pstree -ps $$`.
psmisc already installed (23.7-1build1).
```text
My shell PID: 1418
systemd(1)───sshd(1300)───sshd(1301)───sshd(1417)───bash(1418)───pstree(2611)
```
Shell parent is sshd 1417; pstree is a child, not an ancestor. Verified.

## 3. Docker threads
Method 1: `ps -p "$pid" -o pid,comm,nlwp`
```text
PID COMMAND NLWP
916 dockerd 9
```
NLWP reports nine threads.

Method 2: `grep '^Threads:' /proc/916/status`
```text
Threads:        9
```
Both methods report 9 threads for dockerd (PID 916). NLWP and the kernel's Threads field agree. Verified.

## 4. Process states and signals
Commands:
```bash
sleep 1000 &
sleep_pid=$!
echo "Process PID: $sleep_pid"
ps -p "$sleep_pid" -o pid,ppid,stat,cmd
kill -SIGSTOP "$sleep_pid"
sleep 1
ps -p "$sleep_pid" -o pid,ppid,stat,cmd
kill -SIGCONT "$sleep_pid"
sleep 1
ps -p "$sleep_pid" -o pid,ppid,stat,cmd
kill -SIGTERM "$sleep_pid"
wait "$sleep_pid"
ps -p "$sleep_pid" -o pid,ppid,stat,cmd
```
Actual observations:
| Operation | PID | PPID | STAT | CMD |
|---|---:|---:|---|---|
| Start | 3665 | 1418 | S | sleep 1000 |
| SIGSTOP | 3665 | 1418 | T | sleep 1000 |
| SIGCONT | 3665 | 1418 | S | sleep 1000 |
| SIGTERM | — | — | — | No process row |
Shell reported Stopped after SIGSTOP and Terminated after SIGTERM. Same PID and parent throughout stop/resume. Verified.

## 5. Memory and load
Commands: `uptime` and `top -b -n 1 -o %MEM | head -n 12`.
Actual output:
```text
09:04:47 up 19 min, 2 users, load average: 0.03, 0.01, 0.00
top - 09:05:27 up 20 min, 2 users, load average: 0.01, 0.01, 0.00
Tasks: 164 total, 1 running, 163 sleeping, 0 stopped, 0 zombie
%Cpu(s): 0.0 us, 4.5 sy, 0.0 ni, 95.5 id, 0.0 wa, 0.0 hi, 0.0 si, 0.0 st
MiB Mem : 7776.2 total, 6961.8 free, 560.0 used, 506.7 buff/cache
MiB Swap: 0.0 total, 0.0 free, 0.0 used. 7216.1 avail Mem
PID USER PR NI VIRT RES SHR S %CPU %MEM TIME+ COMMAND
916 root 20 0 1954576 89128 64048 S 0.0 1.1 0:00.35 dockerd
641 root 20 0 1749040 42748 30536 S 0.0 0.5 0:00.94 contain+
580 root 20 0 1854696 41712 28084 S 0.0 0.5 0:00.28 snapd
1188 root 20 0 2138420 31336 18924 S 0.0 0.4 0:00.78 ssm-age+
224 root rt 0 288964 27296 8764 S 0.0 0.3 0:00.09 multipa+
```
Top three: dockerd (87.04 MiB), contain+ (41.75 MiB), snapd (40.73 MiB). contain+ is truncated, likely containerd but not confirmed. RAM used approximately 7.2%; CPU idle 95.5%. Load averages are low and differ because snapshots were taken 40 seconds apart. Batch memory sorting verified; interactive M key not independently evidenced.

## 6. Zombie process
```bash
bash -c 'sleep 1 & exec sleep 60' &
zombie_parent=$!
echo "Parent PID: $zombie_parent"
sleep 2
ps -o pid,ppid,stat,cmd --ppid "$zombie_parent"
kill -SIGTERM "$zombie_parent"
wait "$zombie_parent"
```
Actual output:
```text
[1] 5147
Parent PID: 5147
PID PPID STAT CMD
5149 5147 Z [sleep] <defunct>
[1]+ Terminated bash -c 'sleep 1 & exec sleep 60'
```
Child exited without parent collecting its exit status. Z state verified. Test parent terminated; subsequent zombie reaping not independently checked.

## Status
All six questions have practical evidence supplied by learner. Both Docker thread-count methods verified. Question 5 uses batch memory sorting; interactive M key not independently evidenced. Zombie reaping after cleanup not independently checked. No fabricated machine results.
