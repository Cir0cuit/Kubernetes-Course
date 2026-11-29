<#
create-vms.ps1 - create the three course VMs with Multipass on Windows 10/11.
  controlplane, worker-1, worker-2 : Ubuntu 24.04 LTS, 2 CPUs, 4 GB RAM, 20 GB disk each.
Linux/macOS users: run create-vms.sh instead (same result).

Runs on: your Windows computer, in PowerShell (Windows PowerShell 5.1 or PowerShell 7), from the
         repository root:
             powershell -ExecutionPolicy Bypass -File labs\vms\multipass\create-vms.ps1
         (-ExecutionPolicy Bypass only affects this one run; Windows blocks unsigned scripts by default.)
Needs:   Multipass 1.17.1 or newer - install the official .msi from
         https://canonical.com/multipass/download/windows (winget/Chocolatey packages lag behind).
         Multipass 1.17 uses a driver built on Windows' Host Compute System, which works on Windows
         Home too; the "Virtual Machine Platform" Windows feature must be enabled.
         About 12 GB of free RAM and 60 GB of free disk.

What it does:
  1. launches each VM with cloud-init.yaml (or starts it if it exists but is stopped)
  2. waits until cloud-init has finished inside each VM
  3. copies the course scripts into each VM under ~/labs/ (kubeadm/ and scripts/)
  4. writes all three node names into /etc/hosts on every VM
  5. creates an SSH key on controlplane and authorizes it on all nodes ('ssh worker-1' just works)
It does NOT install Kubernetes - that is module 2.02 (labs/kubeadm/).

Parameters (all optional):  -Image 24.04 -Cpus 2 -Memory 4G -Disk 20G
  e.g. smaller VMs on a computer with 16 GB of RAM:  ... create-vms.ps1 -Memory 3G

Idempotent: re-running skips VMs that are already running and re-applies steps 3-5.
Remove everything:  multipass delete --purge controlplane worker-1 worker-2
#>
param(
    [string]$Image  = '24.04',   # Ubuntu 24.04 LTS ("noble"); 'multipass find' lists available images
    [int]   $Cpus   = 2,         # kubeadm requires 2 CPUs on the control plane
    [string]$Memory = '4G',
    [string]$Disk   = '20G'
)

# Stop on PowerShell errors. (Native programs such as multipass.exe do not throw on failure, so we
# check their exit code in Invoke-Multipass below.)
$ErrorActionPreference = 'Stop'

$Nodes     = @('controlplane', 'worker-1', 'worker-2')
$ScriptDir = $PSScriptRoot                                      # labs\vms\multipass
$LabsDir   = (Resolve-Path (Join-Path $ScriptDir '..\..')).Path # labs\
$CloudInit = Join-Path $ScriptDir 'cloud-init.yaml'
$VmLabs    = '/home/ubuntu/labs'                                # where the scripts go inside each VM

function Write-Step([string]$Message) { Write-Host "`n>> $Message" -ForegroundColor Cyan }

# Run multipass.exe with the given arguments; throw if it exits with a non-zero code.
function Invoke-Multipass {
    & multipass @args
    if ($LASTEXITCODE -ne 0) { throw "multipass $($args -join ' ') failed with exit code $LASTEXITCODE" }
}

# Current state of an instance ("Running", "Stopped", "Suspended", "Deleted", ...) or '' if absent.
# 'multipass info' prints lines like "State:          Running". It writes an error to stderr when the
# instance does not exist; we ignore that (ErrorActionPreference Continue only inside this function,
# because Windows PowerShell 5.1 would otherwise turn native stderr output into a terminating error).
function Get-VmState([string]$Name) {
    $ErrorActionPreference = 'Continue'
    $info = & multipass info $Name 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $info) { return '' }
    $line = $info | Where-Object { $_ -match '^State:\s+(\S+)' } | Select-Object -First 1
    if ($line -match '^State:\s+(\S+)') { return $Matches[1] }
    return ''
}

# --- checks -----------------------------------------------------------------------------------------
if (-not (Get-Command multipass -ErrorAction SilentlyContinue)) {
    throw 'multipass not found. Install the .msi from https://canonical.com/multipass/download/windows and open a new PowerShell window.'
}
if (-not (Test-Path $CloudInit)) { throw "missing $CloudInit" }

# Warn on versions older than 1.17.1 (file-transfer security fix; this script uses 'multipass transfer').
$versionLine = (& multipass version | Select-Object -First 1)
Write-Host "Using $versionLine"
if ($versionLine -match '(\d+)\.(\d+)\.(\d+)') {
    $mpVersion = [version]"$($Matches[1]).$($Matches[2]).$($Matches[3])"
    if ($mpVersion -lt [version]'1.17.1') {
        Write-Warning "Multipass $mpVersion is older than 1.17.1. Please update from canonical.com/multipass."
    }
}

# --- 1. launch or start the VMs ---------------------------------------------------------------------
foreach ($node in $Nodes) {
    $state = Get-VmState $node
    switch ($state) {
        '' {
            Write-Step "Launching $node (Ubuntu $Image, $Cpus CPU, $Memory RAM, $Disk disk) - a few minutes"
            # --cloud-init: first-boot config. --timeout 900: allow 15 min for download + cloud-init
            # (the default limit is 5 min per phase, too short on slow connections).
            Invoke-Multipass launch $Image --name $node --cpus $Cpus --memory $Memory --disk $Disk `
                --cloud-init $CloudInit --timeout 900
        }
        'Running' { Write-Step "$node already running - skipping launch" }
        'Deleted' {
            # 'multipass delete' without --purge only marks an instance deleted; 'recover' brings it back.
            Write-Step "$node was deleted but not purged - recovering it"
            Invoke-Multipass recover $node
            Invoke-Multipass start $node
        }
        default {
            Write-Step "$node is $state - starting it"
            Invoke-Multipass start $node
        }
    }
}

# --- 2-3. wait for cloud-init and copy the course scripts -------------------------------------------
# Work from inside labs\ and pass RELATIVE paths to 'multipass transfer': an absolute Windows path
# such as C:\... contains a colon, which multipass uses to separate instance name and path.
Push-Location $LabsDir
try {
    $kubeadmFiles = @(Get-ChildItem 'kubeadm\*.sh') + @(Get-Item 'kubeadm\join-worker.md') |
        ForEach-Object { Resolve-Path -Relative $_.FullName }
    $scriptFiles  = @('scripts\exam-shell-setup.sh', 'vms\lab-node-setup.sh') |
        ForEach-Object { Resolve-Path -Relative $_ }

    foreach ($node in $Nodes) {
        Write-Step "Preparing $node"
        # Blocks until cloud-init is done; it may exit non-zero for harmless warnings, so no exit check.
        & multipass exec $node '--' cloud-init status --wait

        Invoke-Multipass exec $node '--' mkdir -p "$VmLabs/kubeadm" "$VmLabs/scripts"
        Invoke-Multipass transfer @kubeadmFiles "${node}:$VmLabs/kubeadm/"
        Invoke-Multipass transfer @scriptFiles  "${node}:$VmLabs/scripts/"
        # A Windows checkout may have CRLF line endings, which break bash ("$'\r': command not found").
        # Strip them inside the VM, then make the scripts executable.
        Invoke-Multipass exec $node '--' bash -c "sed -i 's/\r`$//' $VmLabs/kubeadm/*.sh $VmLabs/scripts/*.sh && chmod +x $VmLabs/kubeadm/*.sh $VmLabs/scripts/*.sh"
        # Install the helper system-wide as /usr/local/sbin/lab-node-setup.
        Invoke-Multipass exec $node '--' sudo install -m 0755 "$VmLabs/scripts/lab-node-setup.sh" /usr/local/sbin/lab-node-setup
    }
}
finally {
    Pop-Location
}

# --- 4. node names in /etc/hosts --------------------------------------------------------------------
Write-Step 'Collecting IP addresses'
# The IP each VM uses to reach the outside world = its main address on the Multipass network.
# 'ip route get' only looks up a route; the regex picks the address after 'src'.
$ips = @{}
foreach ($node in $Nodes) {
    $route = (& multipass exec $node '--' ip -4 route get 1.1.1.1) -join ' '
    if ($route -notmatch 'src\s+(\d+\.\d+\.\d+\.\d+)') { throw "could not read the IP of $node" }
    $ips[$node] = $Matches[1]
    Write-Host "  ${node}: $($ips[$node])"
}

Write-Step 'Writing /etc/hosts on every node'
foreach ($node in $Nodes) {
    Invoke-Multipass exec $node '--' sudo lab-node-setup hosts $ips['controlplane'] $ips['worker-1'] $ips['worker-2']
}

# --- 5. SSH from controlplane to every node ---------------------------------------------------------
Write-Step 'Setting up SSH keys (controlplane -> all nodes)'
# 'ssh-key' prints the public key as its last line.
$pubKey = (& multipass exec controlplane '--' sudo lab-node-setup ssh-key | Select-Object -Last 1).Trim()
foreach ($node in $Nodes) {
    Invoke-Multipass exec $node '--' sudo lab-node-setup authorize-key $pubKey
}
# Prove it works: run 'hostname' on worker-1 over SSH, from controlplane.
Invoke-Multipass exec controlplane '--' ssh -o BatchMode=yes worker-1 hostname

# --- summary ----------------------------------------------------------------------------------------
Write-Step 'All VMs are ready'
& multipass list
Write-Host @'

Next steps (module 2.02 explains each one):
  multipass shell controlplane                      # open a shell on a VM (same for worker-1/2)
  sudo bash ~/labs/kubeadm/install-prereqs.sh       # on ALL three VMs
  sudo bash ~/labs/kubeadm/init-controlplane.sh     # on controlplane only
  then join the workers: ~/labs/kubeadm/join-worker.md
Stop / start all VMs:  multipass stop --all  /  multipass start --all
'@
