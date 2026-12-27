# SC-500 Perú · Proteger Azure Storage: SAS, firewall y Defender
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        New-LabStorage "stsc500$Suffix"
        if (-not @(Invoke-AzJson monitor log-analytics workspace list -g $Rg | Where-Object name -eq 'law-sc500-storage')) {
          Invoke-Az monitor log-analytics workspace create -g $Rg -n law-sc500-storage -l $Location -o none
        }
        Invoke-Az storage account show -g $Rg -n "stsc500$Suffix" --query '{Name:name,Default:networkRuleSet.defaultAction,TLS:minimumTlsVersion}' -o table
    }
    'Network' {
        Require-LabGroup
        if (-not @(Invoke-AzJson network vnet list -g $Rg | Where-Object name -eq 'vnet-storage')) { Invoke-Az network vnet create -g $Rg -n vnet-storage -l $Location --address-prefixes 10.30.0.0/16 --subnet-name snet-storage --subnet-prefixes 10.30.1.0/24 -o none }
        Invoke-Az network vnet subnet update -g $Rg --vnet-name vnet-storage -n snet-storage --service-endpoints Microsoft.Storage -o none
        $subnet=Invoke-Az network vnet subnet show -g $Rg --vnet-name vnet-storage -n snet-storage --query id -o tsv
        $st=Invoke-AzJson storage account show -g $Rg -n "stsc500$Suffix"
        if (-not @($st.networkRuleSet.virtualNetworkRules | Where-Object virtualNetworkResourceId -eq $subnet)) { Invoke-Az storage account network-rule add -g $Rg --account-name $st.name --subnet $subnet -o none }
        Invoke-Az storage account network-rule list -g $Rg --account-name $st.name -o json
    }
    'Diagnostics' {
        Require-LabGroup
        $sid=Invoke-Az storage account show -g $Rg -n "stsc500$Suffix" --query id -o tsv
        $law=Invoke-Az monitor log-analytics workspace show -g $Rg -n law-sc500-storage --query id -o tsv
        $logFile=Join-Path ([IO.Path]::GetTempPath()) "sc500-logs-$Suffix.json"
        try {
          Set-Content -LiteralPath $logFile -Value '[{"category":"StorageRead","enabled":true},{"category":"StorageWrite","enabled":true},{"category":"StorageDelete","enabled":true}]' -Encoding utf8
          Invoke-Az monitor diagnostic-settings create --name sc500-blob --resource "$sid/blobServices/default" --workspace $law --export-to-resource-specific true --logs "@$logFile" -o none
        } finally { Remove-Item -LiteralPath $logFile -Force -ErrorAction SilentlyContinue }
    }
    'TestFirewall' {
        Require-LabGroup
        $st="stsc500$Suffix"
        $account=Invoke-AzJson storage account show -g $Rg -n $st
        if ($account.networkRuleSet.defaultAction -ne 'Deny' -or $account.publicNetworkAccess -eq 'Disabled') { throw 'Habilita Selected networks y solo IP exacta antes de probar.' }
        $rules=@($account.networkRuleSet.ipRules)
        if ($rules.Count -ne 1 -or $rules[0].ipAddressOrRange -notmatch '^\d{1,3}(\.\d{1,3}){3}(/32)?$') { throw 'Debe existir exactamente una regla IP del instructor, no un rango amplio.' }
        if (-not @($account.networkRuleSet.virtualNetworkRules)) { throw 'Ejecuta Network antes de la prueba.' }
        $allowedIP=$rules[0].ipAddressOrRange
        $oldKey=$env:AZURE_STORAGE_KEY
        $tmp=Join-Path ([IO.Path]::GetTempPath()) "sc500-sample-$Suffix.json"
        try {
          $env:AZURE_STORAGE_KEY=Invoke-Az storage account keys list -g $Rg -n $st --query '[0].value' -o tsv
          Invoke-Az storage container create --account-name $st -n training-data --public-access off -o none
          Set-Content -LiteralPath $tmp -Value '{"model":"training-only","classification":"synthetic"}' -Encoding utf8
          Invoke-Az storage blob upload --account-name $st -c training-data -n sample.json --file $tmp --overwrite true -o none
          $start=(Get-Date).ToUniversalTime().AddMinutes(-5).ToString('yyyy-MM-ddTHH:mmZ')
          $expiry=(Get-Date).ToUniversalTime().AddMinutes(45).ToString('yyyy-MM-ddTHH:mmZ')
          $policy="read-$([guid]::NewGuid().ToString('N').Substring(0,6))"
          Invoke-Az storage container policy create --account-name $st -c training-data -n $policy --permissions r --start $start --expiry $expiry -o none
          $sas=Invoke-Az storage container generate-sas --account-name $st -n training-data --policy-name $policy --https-only -o tsv
          if (-not $sas) { throw 'SAS vacío.' }
          $url="https://$st.blob.core.windows.net/training-data/sample.json?$sas"
          $before=(Invoke-WebRequest -Uri $url -SkipHttpErrorCheck -TimeoutSec 25).StatusCode
          Write-Host "HTTP antes: $before"
          if ($before -ne 200) { throw 'No se comprobó la línea base; revisar IP, política y SAS.' }
          # Revocar la política antes del cierre de red impide comprobar el mismo token: no hacerlo aún.
          Invoke-Az storage account network-rule remove -g $Rg --account-name $st --ip-address $allowedIP -o none
          $after=(Invoke-WebRequest -Uri $url -SkipHttpErrorCheck -TimeoutSec 25).StatusCode
          Write-Host "HTTP después: $after"
          if ($after -ne 403) { Write-Warn 'Esperar propagación y revisar estado de red. No atribuir éxito al firewall todavía.' }
        } finally { $env:AZURE_STORAGE_KEY=$oldKey; Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
    }
    'Validate' {
        Require-LabGroup
        Invoke-Az storage account show -g $Rg -n "stsc500$Suffix" --query '{Name:name,HTTPS:enableHttpsTrafficOnly,TLS:minimumTlsVersion,Anonymous:allowBlobPublicAccess,Default:networkRuleSet.defaultAction,IPRules:networkRuleSet.ipRules,PublicNetwork:publicNetworkAccess}' -o table
    }
    'Cleanup' {
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
