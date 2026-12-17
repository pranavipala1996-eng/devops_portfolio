# A1.1 — Lab Setup and Verification

**Day 1 | 90 minutes | Deliverable: `setup-check.txt`**

## Assignment
Set up Ubuntu 22.04 or 24.04 using VirtualBox (2 vCPU, 4 GB RAM, 30 GB disk), WSL2 or a cloud VM. Create GitHub and Docker Hub accounts. Install Git, curl, Vim, unzip, Java 17, Docker, kubectl, Kind, Helm 3 and Node.js 22. Verify versions and run Docker without sudo.

## Solution
1. Create the Ubuntu environment and accounts at https://github.com and https://hub.docker.com.
2. Run `bash install.sh` on the Ubuntu lab machine (AMD64). Review remote installation scripts before execution. Docker group membership grants root-equivalent privileges.
3. Log out and back in to apply Docker group membership. Ensure the Docker daemon is running.
4. Run `bash verify.sh` to generate actual `setup-check.txt` output.
5. Review the output, update the checklist and commit the evidence.

## Acceptance criteria
- [ ] Ubuntu and accounts ready
- [ ] All tools installed and versions printed
- [ ] Java 17, Node.js 22 and Helm 3 verified
- [ ] Docker works without sudo
- [ ] Hello from Docker! printed
- [ ] Actual setup-check.txt committed

## Status
Solution documented; execution and verification pending on the learner's machine. The initial setup-check.txt is a placeholder, not evidence.

## Learning outcomes
Linux package management, Docker permissions, Kubernetes tooling, shell scripting and Git documentation.
