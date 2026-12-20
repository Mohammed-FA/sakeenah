<#
Builds the browser version for iPhone (Safari) into artifacts\web, ready for any static HTTPS host.
  -BaseHref   the path it is served from, for example /sakeenah/ on GitHub Pages
  -Config     a --dart-define-from-file JSON, such as config\production.json, so the app reads duas from the server
#>
param([string]$BaseHref = '/', [string]$Config = '')
$ErrorActionPreference = 'Stop'
$root = Resolve-Path "$PSScriptRoot\..\.."
$out = "$root\artifacts\web"

Push-Location "$root\mobile"
try {
    # Nothing may come from a CDN, or the app would not open offline.
    flutter build web --release --no-web-resources-cdn --no-wasm-dry-run --base-href $BaseHref -o $out $(if ($Config) { "--dart-define-from-file=$Config" })
    if ($LASTEXITCODE -ne 0) { throw 'flutter build web failed' }
}
finally { Pop-Location }

# Safari uses the plain canvaskit; the other renderers are only fetched by browsers that want them.
$files = Get-ChildItem $out -Recurse -File | Where-Object {
    $_.Name -notmatch '\.(symbols|map|config)$|^(sw\.js|\.last_build_id|flutter_service_worker\.js|version\.json|NOTICES)$' -and
    $_.FullName -notmatch 'canvaskit\\(chromium|webparagraph|experimental_webparagraph|wimp|skwasm)'
} | Sort-Object FullName
$hash = [BitConverter]::ToString([Security.Cryptography.SHA256]::Create().ComputeHash(
    [Text.Encoding]::UTF8.GetBytes(($files | ForEach-Object { $_.Name + (Get-FileHash $_.FullName).Hash }) -join ''))).Replace('-', '').Substring(0, 12).ToLower()
$list = @("'./'") + ($files | Where-Object Name -ne 'index.html' | ForEach-Object {
    "'" + (($_.FullName.Substring($out.Length + 1) -split '\\' | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/') + "'" })
$sw = [IO.File]::ReadAllText("$out\sw.js").Replace('__VERSION__', $hash).Replace('/*__FILES__*/', $list -join ', ')
[IO.File]::WriteAllText("$out\sw.js", $sw)

# IIS hosts do not know these types; other hosts ignore the file.
@'
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <system.webServer>
    <staticContent>
      <remove fileExtension=".wasm" /><mimeMap fileExtension=".wasm" mimeType="application/wasm" />
      <remove fileExtension=".json" /><mimeMap fileExtension=".json" mimeType="application/json" />
      <remove fileExtension=".webp" /><mimeMap fileExtension=".webp" mimeType="image/webp" />
      <remove fileExtension=".db" /><mimeMap fileExtension=".db" mimeType="application/octet-stream" />
      <remove fileExtension=".bin" /><mimeMap fileExtension=".bin" mimeType="application/octet-stream" />
      <remove fileExtension=".frag" /><mimeMap fileExtension=".frag" mimeType="application/octet-stream" />
    </staticContent>
    <httpProtocol><customHeaders><add name="Cache-Control" value="no-cache" /></customHeaders></httpProtocol>
  </system.webServer>
</configuration>
'@ | Set-Content "$out\web.config" -Encoding utf8
"{0} files, {1:n1} MB stored on the phone, version {2}" -f $files.Count, (($files | Measure-Object Length -Sum).Sum / 1MB), $hash
