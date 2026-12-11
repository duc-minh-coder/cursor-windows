$ErrorActionPreference = 'Stop'
$roles = @('Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand','Pin','Person')
$destination = Join-Path $env:LOCALAPPDATA 'Doraemon-Gadget-Club-Animated'
$files = foreach ($role in $roles) {
    if ($role -in @('Arrow','AppStarting','Wait','Crosshair','IBeam','NWPen','No')) { "$role.ani" } else { "$role.cur" }
}
foreach ($file in $files) {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot "$file") -PathType Leaf)) {
        throw "Missing $file. Extract all files from the ZIP before installing."
    }
}
New-Item -ItemType Directory -Path $destination -Force | Out-Null
foreach ($file in $files) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$file") -Destination $destination -Force
}
$schemes = 'HKCU:\Control Panel\Cursors\Schemes'
New-Item -Path $schemes -Force | Out-Null
$paths = foreach ($file in $files) { Join-Path $destination $file }
New-ItemProperty -Path $schemes -Name 'Doraemon Gadget Club Animated' -Value ($paths -join ',') -PropertyType String -Force | Out-Null
Write-Host 'Choose Doraemon Gadget Club Animated under Pointers > Scheme, then click Apply.'
Start-Process control.exe -ArgumentList 'main.cpl,,1'
