param([switch]$RefreshOnly)
$ErrorActionPreference = 'Stop'

function Update-MousePointers {
    Add-Type -Namespace CursorPack -Name NativeMethods -MemberDefinition @"
[System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true)]
public static extern bool SystemParametersInfoW(uint action, uint param, System.IntPtr data, uint flags);
"@
    # SPI_SETCURSORS reloads the current user's saved pointers.
    if (![CursorPack.NativeMethods]::SystemParametersInfoW(0x57, 0, [IntPtr]::Zero, 0)) {
        throw "Cannot reload pointers. Windows error $([Runtime.InteropServices.Marshal]::GetLastWin32Error())."
    }
}

if ($RefreshOnly) {
    # At sign-in, respect any later changes made in Mouse Properties.
    Update-MousePointers
    return
}

$scheme = 'Doraemon Gadget Club Animated'
$destination = Join-Path $env:LOCALAPPDATA 'Doraemon-Gadget-Club-Animated'
$roles = @('Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand','Pin','Person')
$files = foreach ($role in $roles) {
    $matchesForRole = @('ani','cur' | ForEach-Object { "$role.$_" } | Where-Object {
        Test-Path -LiteralPath (Join-Path $PSScriptRoot $_) -PathType Leaf
    })
    if ($matchesForRole.Count -ne 1) {
        throw "Expected one cursor for $role. Extract the complete pack into a clean folder."
    }
    $matchesForRole[0]
}

New-Item -ItemType Directory -Path $destination -Force | Out-Null
$paths = foreach ($file in $files) {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $file) -Destination $destination -Force
    Join-Path $destination $file
}

$cursors = 'HKCU:\Control Panel\Cursors'
$schemes = "$cursors\Schemes"
$themes = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
foreach ($key in @($cursors, $schemes, $themes, $run)) {
    if (!(Test-Path -LiteralPath $key)) {
        New-Item -Path $key -Force | Out-Null
    }
}

New-ItemProperty -Path $schemes -Name $scheme -Value ($paths -join ',') -PropertyType String -Force | Out-Null
for ($i = 0; $i -lt $roles.Count; $i++) {
    New-ItemProperty -Path $cursors -Name $roles[$i] -Value $paths[$i] -PropertyType ExpandString -Force | Out-Null
}
Set-Item -Path $cursors -Value $scheme
New-ItemProperty -Path $cursors -Name 'Scheme Source' -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path $themes -Name ThemeChangesMousePointers -Value 0 -PropertyType DWord -Force | Out-Null

# All packs share one startup entry. Never reinstall a pack at sign-in.
$refreshScript = Join-Path $destination 'RefreshPointers.ps1'
Copy-Item -LiteralPath $PSCommandPath -Destination $refreshScript -Force
$command = '"{0}\powershell.exe" -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "{1}" -RefreshOnly' -f $PSHOME, $refreshScript
New-ItemProperty -Path $run -Name AnimeCursorRefresh -Value $command -PropertyType String -Force | Out-Null
Update-MousePointers
Write-Host "Applied $scheme."
