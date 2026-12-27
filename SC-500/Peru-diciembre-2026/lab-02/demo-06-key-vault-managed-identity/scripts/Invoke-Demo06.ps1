# SC-500 Perú · Key Vault con identidad administrada: 403 → 200
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        $kv = "kv-sc500-$Suffix"
        $vaultId = New-LabVault $kv
        $me = Invoke-Az ad signed-in-user show --query id -o tsv
        Ensure-Role $me User 'Key Vault Secrets Officer' $vaultId
        $app = "app-sc500-$Suffix"
        $plan = "asp-sc500-$Suffix"
        if (-not @(Invoke-AzJson appservice plan list -g $Rg | Where-Object name -eq $plan)) {
          Invoke-Az appservice plan create -g $Rg -n $plan -l $Location --is-linux --sku B1 -o none
        }
        if (-not @(Invoke-AzJson webapp list -g $Rg | Where-Object name -eq $app)) {
          Invoke-Az webapp create -g $Rg -n $app --plan $plan --runtime 'PYTHON:3.12' -o none
        }
        Invoke-Az webapp identity assign -g $Rg -n $app --query principalId -o tsv
    }
    'Deploy' {
        Require-LabGroup
        $kv = "kv-sc500-$Suffix"; $app = "app-sc500-$Suffix"
        Invoke-Az keyvault secret set --vault-name $kv -n demo-secret --value 'SC500-TRAINING-ONLY' --query id -o tsv
        Invoke-Az webapp config appsettings set -g $Rg -n $app --settings "KEY_VAULT_URL=https://$kv.vault.azure.net/" SCM_DO_BUILD_DURING_DEPLOYMENT=true -o none
        Invoke-Az webapp update -g $Rg -n $app --https-only true -o none
        Invoke-Az webapp config set -g $Rg -n $app --startup-file 'gunicorn --bind=0.0.0.0:8000 app:app' -o none
        $src = Join-Path $PSScriptRoot '../../../demo-02-managed-identity'
        $zip = Join-Path ([IO.Path]::GetTempPath()) ("sc500-$Suffix.zip")
        try {
          Compress-Archive -Path (Join-Path $src 'app.py'),(Join-Path $src 'requirements.txt') -DestinationPath $zip -Force
          Invoke-Az webapp deploy -g $Rg -n $app --src-path $zip --type zip -o none
        } finally { Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue }
    }
    'Probe' {
        Require-LabGroup
        $hostName = Invoke-Az webapp show -g $Rg -n "app-sc500-$Suffix" --query defaultHostName -o tsv
        $response = Invoke-WebRequest -Uri "https://$hostName/" -SkipHttpErrorCheck -TimeoutSec 30
        [pscustomobject]@{ Status=$response.StatusCode; Body=$response.Content }
        if ($response.StatusCode -notin 200,403) { throw 'No es una respuesta válida del escenario; revisar inicio y logs.' }
    }
    'Grant' {
        Require-LabGroup
        $v = Invoke-Az keyvault show -g $Rg -n "kv-sc500-$Suffix" --query id -o tsv
        $mi = Invoke-Az webapp identity show -g $Rg -n "app-sc500-$Suffix" --query principalId -o tsv
        Ensure-Role $mi ServicePrincipal 'Key Vault Secrets User' $v
    }
    'Revoke' {
        Require-LabGroup
        $v = Invoke-Az keyvault show -g $Rg -n "kv-sc500-$Suffix" --query id -o tsv
        $mi = Invoke-Az webapp identity show -g $Rg -n "app-sc500-$Suffix" --query principalId -o tsv
        Remove-ExactRole $mi 'Key Vault Secrets User' $v
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
