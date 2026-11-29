# preflight.ps1 - module 0.00 pre-flight check for Windows 10/11.
# Read-only: it changes nothing on your machine. Works in Windows PowerShell 5.1 and PowerShell 7.
# Usage (from the folder that holds this file):
#   powershell -ExecutionPolicy Bypass -File .\preflight.ps1
# The thresholds are this course's recommendations, not official requirements.

$os   = Get-CimInstance Win32_OperatingSystem
$cs   = Get-CimInstance Win32_ComputerSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$disk = Get-PSDrive -Name ($env:SystemDrive.TrimEnd(':'))

$cpus   = [int]$cs.NumberOfLogicalProcessors
$ramGb  = [math]::Floor($cs.TotalPhysicalMemory / 1GB)
$diskGb = [math]::Floor($disk.Free / 1GB)

# If a hypervisor (Hyper-V, WSL2, Docker Desktop) is already running, Windows reports the
# firmware flag as False even though virtualization is enabled. HypervisorPresent covers that case.
if ($cs.HypervisorPresent -or $cpu.VirtualizationFirmwareEnabled) { $virt = 'yes' } else { $virt = 'no' }

$wsl = 'not installed'
if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
  $wslOut = (wsl.exe --version 2>$null) -join ' '
  # wsl.exe writes UTF-16 text; remove the NUL characters so the text is readable.
  $wslOut = $wslOut -replace "`0", ''
  if ($LASTEXITCODE -eq 0 -and $wslOut) { $wsl = 'installed' } else { $wsl = 'old inbox version or not set up (run: wsl --install)' }
}

if (Get-Command docker -ErrorAction SilentlyContinue) { $docker = 'yes' } else { $docker = 'no (installed in module 0.05)' }

Write-Output '== Kubernetes course pre-flight check =='
Write-Output ("OS:                  {0} (build {1})" -f $os.Caption, $os.BuildNumber)
Write-Output ("CPU architecture:    {0}" -f $env:PROCESSOR_ARCHITECTURE)
Write-Output ("Logical CPUs:        {0}" -f $cpus)
Write-Output ("RAM (GB):            {0}" -f $ramGb)
Write-Output ("Free disk on {0}      {1} GB" -f $env:SystemDrive, $diskGb)
Write-Output ("Virtualization:      {0}" -f $virt)
Write-Output ("WSL:                 {0}" -f $wsl)
Write-Output ("docker command:      {0}" -f $docker)
Write-Output ''

if ($ramGb -ge 15 -and $cpus -ge 8 -and $diskGb -ge 100 -and $virt -eq 'yes') {
  $tier = 'Tier 1 - full local lab: kind for Levels 0-1 and three local VMs for Levels 2-3'
} elseif ($ramGb -ge 7 -and $cpus -ge 4 -and $diskGb -ge 40) {
  $tier = 'Tier 2 - kind on this machine; node-level labs on Killercoda or cloud VMs'
} else {
  $tier = 'Tier 3 - browser labs (Killercoda) or cloud VMs for everything'
}
Write-Output ("Suggested lab tier:  {0}" -f $tier)
