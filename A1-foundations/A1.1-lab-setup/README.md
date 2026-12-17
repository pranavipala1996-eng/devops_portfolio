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

## AWS EC2 — Selected lab environment

Recommended configuration (actual instance details not yet verified): Ubuntu 22.04/24.04 LTS, x86_64, 2 vCPU, 4 GB RAM (e.g. t3.medium), 30 GB EBS. Check AWS pricing and credits; this configuration is not necessarily free. Restrict SSH access to the appropriate trusted source.

Connect using the EC2 console or SSH, then run:

```bash
cat /etc/os-release
uname -m
free -h
df -h /
sudo apt update
sudo apt install -y git
git clone https://github.com/pranavipala1996-eng/devops_portfolio.git
cd devops_portfolio/A1-foundations/A1.1-lab-setup
bash install.sh
sudo systemctl enable --now docker
```

If the repository is already cloned, use `git pull origin main` instead. Disconnect and reconnect to apply Docker group membership.

```bash
cd ~/devops_portfolio/A1-foundations/A1.1-lab-setup
bash verify.sh
cat setup-check.txt
```

After successful verification, commit the actual output using authenticated Git, or provide the output for upload. Never commit AWS credentials or SSH private keys. Stop the instance when not in use if appropriate; EBS and other resources may still incur charges.
