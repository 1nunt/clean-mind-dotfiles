[CmdletBinding(SupportsShouldProcess=$true)]
param(
 [ValidateSet('YASB','Rainmeter','Flow','Terminals','Nilesoft')][string[]]$Components=@('YASB','Rainmeter','Flow','Terminals'),
 [switch]$Apply,
 [string]$YasbDir=(Join-Path $env:USERPROFILE '.config\yasb'),
 [string]$RainmeterSkins=(Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Rainmeter\Skins'),
 [string]$FlowThemes=(Join-Path $env:APPDATA 'FlowLauncher\Themes'),
 [string]$TerminalDir=(Join-Path $env:LOCALAPPDATA 'CleanMind\Terminals'),
 [string]$NilesoftDir=''
)
$ErrorActionPreference='Stop'
$plan=New-Object System.Collections.Generic.List[object]
function AddFile($component,$relative,$targetRoot,$name){
 if($Components -notcontains $component){return}
 if([string]::IsNullOrWhiteSpace($targetRoot)){throw "Specify destination for $component"}
 if($component -ne 'Terminals' -and -not(Test-Path -LiteralPath $targetRoot -PathType Container)){throw "$component target is missing; install the provider and specify its existing config directory: $targetRoot"}
 $source=Join-Path $PSScriptRoot $relative
 if(-not(Test-Path -LiteralPath $source -PathType Leaf)){throw "Missing source: $relative"}
 $target=Join-Path $targetRoot $name
 $plan.Add([pscustomobject]@{Component=$component;Source=$source;Target=$target;Exists=(Test-Path -LiteralPath $target -PathType Leaf)})
}
AddFile YASB 'config\yasb\config.yaml' $YasbDir 'config.yaml'
AddFile YASB 'config\yasb\styles.css' $YasbDir 'styles.css'
AddFile Rainmeter 'config\rainmeter\Apprentice\Clock\Clock.ini' $RainmeterSkins 'Apprentice\Clock\Clock.ini'
AddFile Rainmeter 'config\rainmeter\Apprentice\ClearMind\ClearMind.ini' $RainmeterSkins 'Apprentice\ClearMind\ClearMind.ini'
AddFile Rainmeter 'config\rainmeter\Apprentice\ClearMind\Artwork.png' $RainmeterSkins 'Apprentice\ClearMind\Artwork.png'
AddFile Flow 'config\flow-launcher\Apprentice.xaml' $FlowThemes 'Apprentice.xaml'
AddFile Terminals 'config\terminals\Welcome.ps1' $TerminalDir 'Welcome.ps1'
AddFile Terminals 'config\terminals\Welcome-CMD.cmd' $TerminalDir 'Welcome-CMD.cmd'
AddFile Nilesoft 'config\nilesoft\shell.nss' $NilesoftDir 'shell.nss'
$plan|Format-Table Component,Target,Exists -AutoSize
if(-not $Apply){Write-Host 'Plan only. Review destinations; use -Apply to copy. No provider is started or stopped.';return}
if(-not $PSCmdlet.ShouldProcess(($plan.Count.ToString()+' files'),'Back up and install selected configurations')){return}
$backup=Join-Path $env:LOCALAPPDATA ('CleanMind\Backups\'+[guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $backup -Force|Out-Null
$journal=New-Object System.Collections.Generic.List[object]
$i=0
foreach($item in $plan){
 $i++;$before=Join-Path $backup ("before-$i")
 if($item.Exists){Copy-Item -LiteralPath $item.Target -Destination $before}
 $journal.Add([pscustomobject]@{Target=$item.Target;Before=$before;Existed=$item.Exists;ExpectedHash=(Get-FileHash -LiteralPath $item.Source -Algorithm SHA256).Hash})
}
$manifest=Join-Path $backup 'manifest.json'
$journal|ConvertTo-Json -Depth 4|Set-Content -Encoding UTF8 -LiteralPath $manifest
Write-Host "Rollback manifest: $manifest"
foreach($item in $plan){
 New-Item -ItemType Directory -Path (Split-Path -Parent $item.Target) -Force|Out-Null
 Copy-Item -LiteralPath $item.Source -Destination $item.Target -Force
 if((Get-FileHash -LiteralPath $item.Source).Hash -ne (Get-FileHash -LiteralPath $item.Target).Hash){throw "Copy verification failed: $($item.Target)"}
}
Write-Host 'Files copied and verified. Activate in each provider manually. No registry, startup, or shell changes.'
