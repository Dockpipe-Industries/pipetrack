# SPDX-License-Identifier: Apache-2.0
param([ValidateSet('x64', 'arm64')][string]$Cpu)

$ErrorActionPreference = 'Stop'
$machine = @{ x64 = 0x8664; arm64 = 0xaa64 }
foreach ($name in 'pipetrack', 'pipetrack-pitch', 'session-contract', 'transport-contract') {
    $path = Join-Path (Get-Location) "$name.exe"
    $bytes = [IO.File]::ReadAllBytes($path)
    $offset = [BitConverter]::ToInt32($bytes, 60)
    if ([BitConverter]::ToUInt32($bytes, $offset) -ne 0x4550 -or
        [BitConverter]::ToUInt16($bytes, $offset + 4) -ne $machine[$Cpu]) {
        throw "$name is not a Windows $Cpu binary"
    }
    Write-Output "Verified $name PE machine $Cpu"
}
