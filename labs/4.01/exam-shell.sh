# exam-shell.sh - the exam-day shell setup from module 4.01 (bash), in the order you type it.
#
# Practice machines:  source labs/4.01/exam-shell.sh
# Real CKA/CKS exam:  type it from memory. The task hosts already have kubectl, the k alias and
#                     completion; only lines 4 and 5 are usually needed there, on EACH host you ssh to.

# 1-3) completion + alias (already done for you on the exam's task hosts)
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k

# 4) generate YAML without creating anything:  k create deploy web --image=nginx:1.30 $do > web.yaml
export do="--dry-run=client -o yaml"

# 5) delete immediately, for Pods you created yourself and are about to replace:  k delete pod web $now
export now="--force --grace-period=0"
