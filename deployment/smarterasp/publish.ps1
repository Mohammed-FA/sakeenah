<#
Builds what SmarterASP.NET (or any IIS host) needs into artifacts\:
  sakeenah-api.zip, sakeenah-admin.zip   the two sites
  sakeenah-database.sql                  safe to run on an empty or an existing database
Requires the .NET 10 SDK.
  -SelfContained   bundles the .NET runtime, for a host that does not offer .NET 10
#>
param([switch]$SelfContained, [string]$DotNet = 'dotnet')
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
$out = "$root\artifacts"
New-Item -ItemType Directory -Force $out | Out-Null
$runtime = if ($SelfContained) { @('-r', 'win-x64', '--self-contained', 'true') } else { @() }

function Invoke-DotNet { & $DotNet @args; if ($LASTEXITCODE -ne 0) { throw "dotnet $($args[0]) failed" } }

Push-Location "$root\backend"
try {
    Invoke-DotNet tool restore
    foreach ($site in 'Api', 'Admin') {
        $dir = "$out\$($site.ToLower())"
        if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
        Invoke-DotNet publish "src\Sakeenah.$site" -c Release -o $dir @runtime --nologo '-m:1'
        # Local settings never leave the machine.
        Get-ChildItem $dir -Filter 'appsettings.*.json' | Remove-Item
        Compress-Archive "$dir\*" "$out\sakeenah-$($site.ToLower()).zip" -Force
    }
    Invoke-DotNet ef migrations script --idempotent -p src\Sakeenah.Infrastructure -s src\Sakeenah.Api -o "$root\database\migrations\sakeenah-database.sql" --configuration Release
    # sqlcmd turns this option off by default, and the filtered indexes need it.
    $sql = "$root\database\migrations\sakeenah-database.sql"
    $body = [IO.File]::ReadAllText($sql)
    [IO.File]::WriteAllText($sql, "SET QUOTED_IDENTIFIER ON;`r`nGO`r`n" + $body, [Text.Encoding]::UTF8)
    Copy-Item $sql $out
}
finally { Pop-Location }
Get-ChildItem $out -File | Select-Object Name, @{ n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } }
