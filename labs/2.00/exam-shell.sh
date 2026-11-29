# Exam-style shell setup for module 2.00 (bash).
# Load it into your current shell with:   source labs/2.00/exam-shell.sh
# Make it permanent (practice machine only): echo "source $PWD/labs/2.00/exam-shell.sh" >> ~/.bashrc
#
# On the real CKA/CKS exam hosts, kubectl, the k alias and bash completion are already set up.
# The two variables below are NOT pre-set there: type them yourself on each host you ssh to.

# 1) kubectl completion for the current shell (needs the bash-completion package).
source <(kubectl completion bash)

# 2) Short alias, and make completion work for the alias too.
alias k=kubectl
complete -o default -F __start_kubectl k

# 3) Generate YAML without creating anything:  k run web --image=nginx:1.30 $do > pod.yaml
export do="--dry-run=client -o yaml"

# 4) Delete immediately, skipping graceful termination:  k delete pod web $now
#    Use only for Pods you are sure are disposable (see module 2.00, "Force deletion").
export now="--force --grace-period=0"
