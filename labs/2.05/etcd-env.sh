# etcd-env.sh - connection settings for etcdctl on a kubeadm control-plane node (module 2.05).
#
# etcdctl reads every global flag from an environment variable named ETCDCTL_<FLAG>, upper-case,
# dashes turned into underscores:  --cacert -> ETCDCTL_CACERT, --endpoints -> ETCDCTL_ENDPOINTS.
# Source this file in a ROOT shell, then etcdctl needs no flags:
#
#   sudo -i                       # become root first: sudo drops exported variables by default
#   source /root/etcd-env.sh      # (copy the file there first)
#   etcdctl endpoint health
#   etcdctl snapshot save /root/backup.db
#
# The paths are kubeadm defaults. Always confirm them in /etc/kubernetes/manifests/etcd.yaml:
#   --trusted-ca-file -> CACERT, --cert-file -> CERT, --key-file -> KEY, --listen-client-urls -> ENDPOINTS
export ETCDCTL_ENDPOINTS=https://127.0.0.1:2379
export ETCDCTL_CACERT=/etc/kubernetes/pki/etcd/ca.crt
export ETCDCTL_CERT=/etc/kubernetes/pki/etcd/server.crt
export ETCDCTL_KEY=/etc/kubernetes/pki/etcd/server.key
