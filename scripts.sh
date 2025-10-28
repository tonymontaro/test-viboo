# Force delete pod, ignoring graceful shutdown period

k delete pod worker-0 --force --grace-period=0

# check current kustomize yml
k kustomize  minikube/ > charts/kustomize.yml && code charts/kustomize.yml
