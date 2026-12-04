# Renders the README images from readme-cards.html with Edge (headless), at 2x for sharp text.
# Usage (PowerShell, from anywhere):  .\assets\src\render-cards.ps1
$src   = Join-Path $PSScriptRoot 'readme-cards.html'
$outDir = Split-Path $PSScriptRoot -Parent
$edge   = @(
  'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
  'C:\Program Files\Microsoft\Edge\Application\msedge.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge was not found.' }

# id in the html, output file, canvas width, canvas height (CSS pixels; includes room for the hard shadow)
$items = @(
  @('p-address',    'card-address-book.png', 440, 240),
  @('p-storefront', 'card-storefront.png',   440, 240),
  @('p-pokedex',    'card-pokedex.png',      440, 240),
  @('p-capitec',    'card-capitec.png',      440, 240),
  @('difela',       'card-difela.png',       880, 218),
  @('building',     'card-building.png',     880, 108),
  @('stack',        'stack.png',             880, 364)
)

foreach ($i in $items) {
  $id, $name, $w, $h = $i
  $png = Join-Path $outDir $name
  $url = ([System.Uri]$src).AbsoluteUri + '#' + $id
  & $edge --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 `
          --default-background-color=00000000 --window-size="$w,$h" `
          ('--screenshot=' + $png) $url 2>$null | Out-Null   # Edge reports "bytes written" on stderr
  Start-Sleep -Seconds 2
  '{0,-24} {1}x{2} css px' -f $name, $w, $h
}
