param(
    [string]$Key = $env:GOOGLE_MAPS_WEB_API_KEY,
    [string]$OutputDirectory = 'build/web'
)

$ErrorActionPreference = 'Stop'
$index = Join-Path $OutputDirectory 'index.html'
$html = Get-Content -LiteralPath $index -Raw -Encoding UTF8
$script = 'flutter_bootstrap.js'
if ($Key) {
    $script += '?mapsKey=' + [Uri]::EscapeDataString($Key)
}
$html = $html -replace 'src="flutter_bootstrap\.js(?:\?[^"]*)?"', ('src="' + $script + '"')
[IO.File]::WriteAllText((Resolve-Path -LiteralPath $index).Path, $html)
