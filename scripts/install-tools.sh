#!/usr/bin/env bash
# Installs only the tools that are missing (Ubuntu 22.04 / 24.04 / 26.04, also WSL).
#   ./scripts/install-tools.sh
source "$(dirname "$0")/lib.sh"
TF_VERSION=1.10.5

have() { command -v "$1" >/dev/null 2>&1; }

step "Base packages"
sudo apt-get update -qq
sudo apt-get install -y -qq git curl jq unzip openssh-client >/dev/null
ok "git, curl, jq, unzip, ssh"

# downloads go to the home folder: on small instances /tmp is a tiny RAM disk
work=$(mktemp -d -p "$HOME")
trap 'rm -rf "$work"' EXIT

if ! have terraform; then
  step "Terraform $TF_VERSION (official binary)"
  curl -fsSL "https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_linux_amd64.zip" -o "$work/tf.zip"
  unzip -q -o "$work/tf.zip" -d "$work" && sudo install -m 0755 "$work/terraform" /usr/local/bin/terraform
fi
ok "$(terraform version | head -1)"

if ! have ansible; then
  step "Ansible (Ubuntu package)"
  sudo apt-get install -y -qq ansible >/dev/null
fi
ansible-galaxy collection install community.general ansible.posix >/dev/null
ok "$(ansible --version | head -1)"

if ! have aws; then
  step "AWS CLI v2"
  curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "$work/awscliv2.zip"
  unzip -q "$work/awscliv2.zip" -d "$work" && sudo "$work/aws/install" >/dev/null
fi
ok "$(aws --version)"

echo
echo "${c_green}${c_bold}Done.${c_off} Next: aws configure   then   ./scripts/check-tools.sh"
