#!/usr/bin/env bash
set -euo pipefail
[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "This script requires AMD64 Ubuntu."; exit 1; }
sudo apt update
sudo apt install -y git curl vim unzip openjdk-17-jdk
curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
version=$(curl -fsSL https://dl.k8s.io/release/stable.txt)
curl -fsSL "https://dl.k8s.io/release/$version/bin/linux/amd64/kubectl" -o "$tmp/kubectl"
curl -fsSL "https://dl.k8s.io/release/$version/bin/linux/amd64/kubectl.sha256" -o "$tmp/kubectl.sha256"
(cd "$tmp"; echo "$(cat kubectl.sha256)  kubectl" | sha256sum --check)
sudo install -m 0755 "$tmp/kubectl" /usr/local/bin/kubectl
curl -fsSL https://kind.sigs.k8s.io/dl/latest/kind-linux-amd64 -o "$tmp/kind"
sudo install -m 0755 "$tmp/kind" /usr/local/bin/kind
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
sudo apt install -y nodejs
echo "Log out and back in before verification."
