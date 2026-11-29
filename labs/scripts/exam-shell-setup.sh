#!/usr/bin/env bash
# exam-shell-setup.sh - the CKA/CKS terminal setup from the source guide (p.2), made repeatable.
#
# What it sets up for the CURRENT user:
#   ~/.bashrc : kubectl tab completion, the alias k, completion for k, and two helper variables
#               $do  = "--dry-run=client -o yaml"   (generate YAML instead of creating the object)
#               $now = "--force --grace-period=0"    (delete a Pod immediately)
#   ~/.vimrc  : two-space indentation with spaces (YAML forbids tabs), auto-indent, line numbers.
#
# Runs on: any machine where you use kubectl - your computer (bash/WSL2), controlplane, worker-1, worker-2.
# Usage:   bash labs/scripts/exam-shell-setup.sh   then open a new shell, or run: source ~/.bashrc
#
# Idempotent: the .bashrc lines live between two marker comments and are replaced, never duplicated.
# An existing different ~/.vimrc is backed up to ~/.vimrc.bak.<timestamp> first.
#
# In the real exam nothing is pre-configured except what the exam environment documents (kubectl,
# the k alias and completion on the task hosts). Practice typing these lines from memory too: module
# 2.00 explains each one and the exam-day routine.
set -euo pipefail

BASHRC="${HOME}/.bashrc"
VIMRC="${HOME}/.vimrc"
BEGIN_MARK="# >>> k8s-course exam shell setup >>>"
END_MARK="# <<< k8s-course exam shell setup <<<"

# Create ~/.bashrc if it does not exist yet (fresh users on some images have none).
touch "$BASHRC"

# Remove a previous copy of our block (everything between the markers, inclusive) so re-runs
# replace it instead of appending a second copy. sed's /start/,/end/d deletes that line range.
# Written via a temp file instead of 'sed -i' so it also works with macOS (BSD) sed.
TMP_FILE="$(mktemp)"
sed "/^${BEGIN_MARK}\$/,/^${END_MARK}\$/d" "$BASHRC" > "$TMP_FILE"
cat "$TMP_FILE" > "$BASHRC"   # 'cat >' keeps the original file's owner and permissions
rm -f "$TMP_FILE"

# Append the block. The quoted 'EOF' stops the shell from expanding $do / $(...) while writing,
# so the lines land in .bashrc exactly as written and are evaluated at every new shell instead.
cat >> "$BASHRC" <<'EOF'
# >>> k8s-course exam shell setup >>>
# Enable kubectl auto-completion (only if kubectl is installed, so the shell never errors).
if command -v kubectl >/dev/null 2>&1; then
  source <(kubectl completion bash)
fi
# Short alias for kubectl, and make tab completion work for the alias too.
alias k=kubectl
complete -o default -F __start_kubectl k
# Fast imperative YAML generation:  k create deploy web --image=nginx:1.30 $do > web.yaml
export do="--dry-run=client -o yaml"
# Immediate deletion (skips the graceful shutdown wait):  k delete pod web $now
export now="--force --grace-period=0"
# <<< k8s-course exam shell setup <<<
EOF

# The exact .vimrc from the source guide: tabstop/shiftwidth 2, spaces instead of tabs,
# keep indentation of the previous line, show line numbers.
VIMRC_CONTENT='set tabstop=2
set shiftwidth=2
set expandtab
set autoindent
set number'

# Back up an existing, different .vimrc before overwriting it (no backup if it is already identical).
if [[ -f "$VIMRC" ]] && [[ "$(cat "$VIMRC")" != "$VIMRC_CONTENT" ]]; then
  cp "$VIMRC" "${VIMRC}.bak.$(date +%Y%m%d%H%M%S)"
  echo "Backed up your previous ~/.vimrc"
fi
printf '%s\n' "$VIMRC_CONTENT" > "$VIMRC"

# Completion for 'complete' needs the bash-completion package; warn if it is missing.
if [[ ! -f /usr/share/bash-completion/bash_completion ]]; then
  echo "NOTE: install bash-completion for tab completion (Ubuntu: sudo apt-get install -y bash-completion)."
fi

echo "Shell setup written to ${BASHRC} and ${VIMRC}. Run: source ~/.bashrc"
