$ErrorActionPreference = 'Stop'
$roles = @('Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand','Pin','Person')
$destination = Join-Path $env:LOCALAPPDATA 'Nobita-Bounce'
foreach ($role in $roles) {
    if (!(Test-Path -LiteralPath (Join-Path $PSScriptRoot "$role.ani") -PathType Leaf)) {
        throw "Missing $role.ani. Extract all files from the ZIP before installing."
    }
}
New-Item -ItemType Directory -Path $destination -Force | Out-Null
foreach ($role in $roles) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "$role.ani") -Destination $destination -Force
}
$schemes = 'HKCU:\Control Panel\Cursors\Schemes'
New-Item -Path $schemes -Force | Out-Null
$paths = foreach ($role in $roles) { Join-Path $destination "$role.ani" }
New-ItemProperty -Path $schemes -Name 'Nobita Bounce' -Value ($paths -join ',') -PropertyType String -Force | Out-Null
Write-Host 'Choose Nobita Bounce under Pointers > Scheme, then click Apply.'
Start-Process control.exe -ArgumentList 'main.cpl,,1'
