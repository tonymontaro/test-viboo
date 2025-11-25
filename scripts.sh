# Force delete pod, ignoring graceful shutdown period

k delete pod worker-0 --force --grace-period=0

# check current kustomize yml
k kustomize  minikube/ > charts/kustomize.yml && code charts/kustomize.yml

# delete completed pods 
# check them first with: k get pods --field-selector=status.phase==Failed
kk delete pods --field-selector=status.phase==Failed && kk delete pods --field-selector=status.phase==Succeeded

# start minikube with worker.
MINIKUBE_PROFILE=dev-local ./scripts/setup_minikube.sh --profile debug


