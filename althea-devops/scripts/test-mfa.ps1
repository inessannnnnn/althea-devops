# ===================================================================
# Test de la politique MFA - Althea Systems  (test VABF-09, DCT 15.3)
# Usage : ./test-mfa.ps1 -user "admin@althea.local" -MfaCompleted "true"
# ===================================================================
param(
    [string]$user,
    [string]$MfaCompleted
)

Write-Host "=== VABF-09 - Test MFA Althea Systems ==="
Write-Host "Utilisateur teste : $user"

$policy       = Get-Content "identity/mfa-policy.json" | ConvertFrom-Json
$mfaRequired  = $policy.mfa_required

# L'utilisateur exclu (breakglass) n'est pas soumis a la MFA
if ($policy.excluded_users -contains $user) {
    Write-Host "Utilisateur exclu - acces autorise"
    exit 0
}

# Utilisateur dans le perimetre + MFA requise
if ($policy.target_users -contains $user -and $mfaRequired) {
    if ($MfaCompleted -ne "true") {
        Write-Host "ACCESS DENIED : MFA non valide ou absente"
        exit 1
    }
    Write-Host "ACCESS GRANTED : MFA valide"
    exit 0
}

Write-Host "Utilisateur hors perimetre : acces refuse par defaut"
exit 1
