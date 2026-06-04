# ===================================================================
# Gate d'approbation PRE-PROD - Althea Systems  (test VABF-05, DCT 5.4)
# Le deploiement PRE-PROD n'a lieu que si une approbation humaine existe.
# ===================================================================
$approvalFile = "approvals/preprod-approved.txt"

Write-Host "=== Gate PRE-PROD - Althea Systems ==="

# Etape 1 - Verification de l'approbation PRE-PROD
if (-not (Test-Path $approvalFile)) {
    Write-Host "GATE BLOCKED : approbation PRE-PROD absente"
    Write-Host "Le deploiement PRE-PROD est bloque"
    exit 1
}
Write-Host "Approbation detectee :"
Get-Content $approvalFile

# Etape 2 - Build de l'image PRE-PROD
docker build -t althea-preprod:latest -f docker/Dockerfile .
if ($LASTEXITCODE -ne 0) { Write-Host "ERREUR : build PRE-PROD echoue"; exit 1 }

# Etape 3 - Deploiement du conteneur PRE-PROD
docker rm -f althea-preprod 2>$null
docker run -d --name althea-preprod -p 8082:8080 althea-preprod:latest
if ($LASTEXITCODE -ne 0) { Write-Host "ERREUR : deploiement PRE-PROD echoue"; exit 1 }

Write-Host "Deploiement PRE-PROD reussi."
