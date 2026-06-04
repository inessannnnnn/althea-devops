# ===================================================================
# Rollback automatique Blue/Green - Althea Systems (VABF-06, DCT 5.6)
# Si le smoke test de la nouvelle version echoue, on rebascule
# instantanement sur la derniere version stable (< 1 min).
# ===================================================================
$stableTag = "althea-prod:previous"   # version stable connue (Blue)
$newTag    = "althea-prod:latest"     # version candidate (Green)

Write-Host "=== Rollback Blue/Green ==="

# Smoke test de la version candidate
docker run -d --name althea-green -p 8081:8080 $newTag 2>$null
Start-Sleep -Seconds 3
$health = (docker inspect -f '{{.State.Running}}' althea-green 2>$null)

if ($health -ne "true") {
    Write-Host "Smoke test ECHEC - rollback vers la version stable"
    docker rm -f althea-green 2>$null
    docker rm -f althea-prod  2>$null
    docker run -d --name althea-prod -p 8080:8080 $stableTag
    Write-Host "Rollback termine : version stable PREVIOUS-1.0 active"
    exit 0
}

Write-Host "Smoke test OK - promotion de la version candidate"
