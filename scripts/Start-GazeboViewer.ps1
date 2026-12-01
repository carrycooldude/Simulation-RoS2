param(
    [Parameter(Mandatory = $true)]
    [string]$VentunoQIp,

    [Parameter(Mandatory = $true)]
    [string]$LaptopIp,

    [string]$Partition = 'ventunoq_demo_ros2',

    [string]$GazeboProject = (Join-Path $env:USERPROFILE 'gz-harmonic-gui'),
    [string]$PixiExe = (Join-Path $env:USERPROFILE '.pixi\bin\pixi.exe')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $PixiExe)) {
    throw "Pixi was not found at '$PixiExe'. Install Pixi or pass -PixiExe with the correct path."
}
if (-not (Test-Path -LiteralPath (Join-Path $GazeboProject 'pixi.toml'))) {
    throw "No pixi.toml found in '$GazeboProject'. Create the Gazebo Harmonic Pixi project first."
}

Set-Location -LiteralPath $GazeboProject
$env:GZ_PARTITION = $Partition
$env:GZ_RELAY = $VentunoQIp
$env:GZ_IP = $LaptopIp

Write-Host "Gazebo GUI client on laptop $LaptopIp"
Write-Host "Gazebo server relay on VENTUNO Q $VentunoQIp"
Write-Host "Partition: $env:GZ_PARTITION"
Write-Host "Starting the GUI client. Keep the VENTUNO Q server running."
& $PixiExe run gz sim -g
