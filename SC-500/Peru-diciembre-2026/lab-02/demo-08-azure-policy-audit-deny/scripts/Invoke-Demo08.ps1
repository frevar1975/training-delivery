# SC-500 Perú · Azure Policy: Audit frente a Deny
# Ejecutar usando Invoke-SC500Demo.ps1; no ejecutar este archivo directo.
if (-not (Get-Command Assert-Context -ErrorAction SilentlyContinue)) { throw 'Ejecuta desde Invoke-SC500Demo.ps1.' }
switch ($Action) {
    'Inspect' {
        if (Get-LabGroup) { Invoke-Az resource list -g $Rg -o table } else { Write-Info 'Grupo aún no creado.' }
    }
    'Prepare' {
        Ensure-LabGroup
        $definition = "sc500-pe-$Suffix"
        $rule = '{"if":{"field":"tags[CentroCosto]","exists":"false"},"then":{"effect":"[parameters(''effect'')]"}}'
        $params = '{"effect":{"type":"String","allowedValues":["Audit","Deny"],"defaultValue":"Audit"}}'
        $f1 = Join-Path ([IO.Path]::GetTempPath()) "sc500-rule-$Suffix.json"
        $f2 = Join-Path ([IO.Path]::GetTempPath()) "sc500-params-$Suffix.json"
        $f3 = Join-Path ([IO.Path]::GetTempPath()) "sc500-effect-$Suffix.json"
        try {
          Set-Content -LiteralPath $f1 -Value $rule -Encoding utf8
          Set-Content -LiteralPath $f2 -Value $params -Encoding utf8
          Set-Content -LiteralPath $f3 -Value '{"effect":{"value":"Audit"}}' -Encoding utf8
          $def = Invoke-Az policy definition create -n $definition --display-name "SC500 PE CentroCosto $Suffix" --mode Indexed --rules "@$f1" --params "@$f2" --query id -o tsv
          Invoke-Az policy assignment create -n sc500-audit --scope $Scope --policy $def --params "@$f3" -o none
        } finally { Remove-Item -LiteralPath $f1,$f2,$f3 -Force -ErrorAction SilentlyContinue }
    }
    'TestAudit' {
        Require-LabGroup
        Invoke-Az network nsg create -g $Rg -n nsg-audit -l $Location -o table
        Invoke-Az policy assignment list --scope $Scope -o table
    }
    'EnableDeny' {
        Require-LabGroup
        $def = Invoke-Az policy definition show -n "sc500-pe-$Suffix" --query id -o tsv
        $f = Join-Path ([IO.Path]::GetTempPath()) "sc500-deny-$Suffix.json"
        try { Set-Content -LiteralPath $f -Value '{"effect":{"value":"Deny"}}' -Encoding utf8
          Invoke-Az policy assignment create -n sc500-deny --scope $Scope --policy $def --params "@$f" -o none
        } finally { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    }
    'TestDeny' {
        Require-LabGroup
        $name = "nsg-deny-$([guid]::NewGuid().ToString('N').Substring(0,6))"
        Test-ExpectedAzError @('network','nsg','create','-g',$Rg,'-n',$name,'-l',$Location,'-o','none') '(?s)(?=.*RequestDisallowedByPolicy)(?=.*sc500-deny)'
        Invoke-Az network nsg create -g $Rg -n nsg-compliant -l $Location --tags CentroCosto=Finanzas -o table
    }
    'Cleanup' {
        Require-LabGroup
        $assignments = @(Invoke-AzJson policy assignment list --scope $Scope | Where-Object { $_.scope -eq $Scope -and $_.name -in 'sc500-audit','sc500-deny' })
        foreach($assignment in $assignments) { Invoke-Az policy assignment delete --name $assignment.name --scope $Scope -o none }
        Invoke-Az policy definition delete -n "sc500-pe-$Suffix" -o none
        Remove-LabGroup
    }
    default { throw 'Acción no implementada' }
}
