# Deploiement sur Amazon EKS (AWS Academy Learner Lab)
$region = "us-east-1"
$cluster = "hotel-eks"
$nodes = "hotel-nodes"

function Check($msg) { if ($LASTEXITCODE -ne 0) { Write-Host "ERREUR : $msg" -ForegroundColor Red; exit 1 } }

$account = aws sts get-caller-identity --query Account --output text --region $region
Check "cles AWS invalides ou expirees"
$role = aws iam get-role --role-name LabRole --query Role.Arn --output text
Check "role LabRole introuvable"
$tag = aws ecr describe-images --repository-name hotel/api-gateway --region $region --query "sort_by(imageDetails[?imageTags!=null],&imagePushedAt)[-1].imageTags[0]" --output text
Check "aucune image dans ECR"

Write-Host "Image a deployer : $tag"
Write-Host "ATTENTION : EKS coute environ 0,21 USD par heure tant qu'il existe, meme apres End Lab." -ForegroundColor Yellow
if ((Read-Host "Tapez OUI pour continuer") -ne "OUI") { exit 0 }

$subnets = aws ec2 describe-subnets --region $region --filters "Name=default-for-az,Values=true" "Name=availability-zone,Values=us-east-1a,us-east-1b" --query "Subnets[].SubnetId" --output text
Check "sous-reseaux introuvables"
$subnets = $subnets -split "\s+"

$existing = aws eks list-clusters --region $region --query "clusters" --output text
if ("$existing" -notmatch $cluster) {
    Write-Host "1/4 Creation du cluster (10 a 15 minutes)..."
    aws eks create-cluster --name $cluster --region $region --role-arn $role --resources-vpc-config "subnetIds=$($subnets -join ',')" | Out-Null
    Check "creation du cluster"
}
aws eks wait cluster-active --name $cluster --region $region
Check "le cluster n'est pas actif"

$groups = aws eks list-nodegroups --cluster-name $cluster --region $region --query "nodegroups" --output text
if ("$groups" -notmatch $nodes) {
    Write-Host "2/4 Creation des 2 machines (3 a 5 minutes)..."
    aws eks create-nodegroup --cluster-name $cluster --nodegroup-name $nodes --region $region --node-role $role --subnets $subnets --instance-types t3.medium --scaling-config "minSize=1,maxSize=2,desiredSize=2" | Out-Null
    Check "creation des noeuds"
}
aws eks wait nodegroup-active --cluster-name $cluster --nodegroup-name $nodes --region $region
Check "les noeuds ne sont pas actifs"

Write-Host "3/4 Deploiement de l'application..."
aws eks update-kubeconfig --name $cluster --region $region
Check "kubeconfig"
helm upgrade --install hotel "$PSScriptRoot\helm\hotel" --namespace hotel --create-namespace --set "image.registry=$account.dkr.ecr.$region.amazonaws.com" --set-string "image.tag=$tag"
Check "helm upgrade"
foreach ($d in "zookeeper","kafka","ms-hotels","ms-reservations","ms-notifications","api-gateway") {
    kubectl rollout status deployment/$d -n hotel --timeout=400s
    Check "$d ne demarre pas"
}

Write-Host "4/4 Adresse publique (patientez 2 a 3 minutes avant de l'ouvrir) :"
Start-Sleep 30
$url = kubectl get svc api-gateway -n hotel -o jsonpath="{.status.loadBalancer.ingress[0].hostname}"
Write-Host "http://$url" -ForegroundColor Green
kubectl get pods,svc -n hotel
