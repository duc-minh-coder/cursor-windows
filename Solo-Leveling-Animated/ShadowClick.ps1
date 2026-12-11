param([switch]$SelfTest)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -Path (Join-Path $PSScriptRoot 'ShadowClick.cs') -ReferencedAssemblies System.Windows.Forms,System.Drawing
[ShadowClick]::Run($SelfTest.IsPresent)
