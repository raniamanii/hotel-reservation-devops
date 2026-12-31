# Suppression des ressources EKS (les images ECR sont conservees)
$region = "us-east-1"
$cluster = "hotel-eks"
aws eks update-kubeconfig --name $cluster --region $region
kubectl delete namespace hotel --ignore-not-found
Start-Sleep 60
aws eks delete-nodegroup --cluster-name $cluster --nodegroup-name hotel-nodes --region $region | Out-Null
aws eks wait nodegroup-deleted --cluster-name $cluster --nodegroup-name hotel-nodes --region $region
aws eks delete-cluster --name $cluster --region $region | Out-Null
aws eks wait cluster-deleted --name $cluster --region $region
Write-Host "Clusters restants (la liste doit etre vide) :"
aws eks list-clusters --region $region
