# A2.5 — Cgroup limits: throttle and OOM-kill

Day 5 | 30 minutes | AWS EC2 Ubuntu

## Troubleshooting
Initial docker run without sudo failed:
```text
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
```
Resolved using sudo. The successful experiment used temp rather than burn; burn was already running, but its creation was not captured.

## Q1 — Half CPU
```bash
sudo docker run -d --name temp --cpus 0.5 alpine sh -c 'while :; do :; done'
sleep 3
sudo docker stats --no-stream burn
sudo docker stats --no-stream temp
```
Actual container ID: 6f03d65af452c82be787b610008b1c9539107e60de018ffdbd4fcc1abafa5f42

Actual stats (separate snapshots):
```text
CONTAINER ID   NAME   CPU %    MEM USAGE / LIMIT      MEM %   NET I/O        BLOCK I/O    PIDS
ed65d3887840   burn   49.50%   1.613MiB / 7.594GiB   0.02%   1.38kB / 126B  1.35MB / 0B  1
6f03d65af452   temp   50.60%   368KiB / 7.594GiB     0.00%   726B / 126B    0B / 0B      1
```
The temp workload consumed approximately half of one logical CPU, consistent with quota enforcement.

## Q2 — Live update
```bash
sudo docker update --cpus 1.5 temp
sleep 3
sudo docker stats --no-stream temp
sudo docker inspect -f 'NanoCPUs={{.HostConfig.NanoCpus}}' temp
```
Actual output:
```text
temp
CONTAINER ID   NAME   CPU %     MEM USAGE / LIMIT    MEM %   NET I/O      BLOCK I/O   PIDS
6f03d65af452   temp   100.11%   368KiB / 7.594GiB    0.00%   796B / 126B  0B / 0B     1
NanoCPUs=1500000000
```
CPU utilization rose from 50.60% to 100.11%, an increase of 49.51 percentage points (97.85% relative). The single-threaded shell loop can use approximately one logical CPU, so it does not saturate the new 1.5 CPU quota. The container ID remained unchanged.

## Q3 — Memory limit
```bash
sudo docker run --name hog --memory 64m --memory-swap 64m alpine sh -c 'tail /dev/zero'
echo "exit code: $?"
sudo docker inspect -f '{{.State.OOMKilled}} {{.State.ExitCode}}' hog
```
Actual output:
```text
exit code: 137
true 137
```
64 MiB memory limit with no additional swap allowance. Exit 137 corresponds to 128 + SIGKILL (9); OOMKilled=true confirms memory-related termination.

## Q4 — CPU versus memory
CPU is a time-based resource: the scheduler throttles tasks when the quota is exhausted until CPU time becomes available. Memory is capacity-based: the kernel attempts reclaim when the limit is reached, and if insufficient memory can be reclaimed, the cgroup OOM mechanism may kill a process. CPU overuse generally causes latency, while memory overuse can terminate a container.

## Cleanup
Actual commands and output:
```text
$ sudo docker rm -f temp
temp
$ sudo docker rm hog
hog
$ sudo docker rm -f burn
burn
$ sudo docker rm -ftemp
unknown shorthand flag: 't' in -temp

Usage:  docker rm [OPTIONS] CONTAINER [CONTAINER...]

Run 'docker rm --help' for more information
$ sudo docker rm -f temp
$ sudo docker ps -a --filter name=burn --filter name=temp --filter name=hog
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
```
The malformed -ftemp option lacked a space between -f and the container name. The corrected repeat removal showed no output in the supplied transcript; temp had already been removed earlier. Final filtered listing contains no matching containers, confirming cleanup.

## Status
All four assignment questions answered using actual learner-supplied evidence for Q1–Q3. Stats whitespace normalized. All test containers removed as verified by the final filtered listing. No additional experiment required.
