[CmdletBinding(SupportsShouldProcess=$true)]
param([Parameter(Mandatory=$true)][string]$Manifest,[switch]$Apply)
$ErrorActionPreference='Stop'
$rows=Get-Content -LiteralPath $Manifest -Raw|ConvertFrom-Json
foreach($row in $rows){
 if(Test-Path -LiteralPath $row.Target -PathType Leaf){
  if((Get-FileHash -LiteralPath $row.Target).Hash -ne $row.ExpectedHash){Write-Warning "Not restoring changed file: $($row.Target)";continue}
 }elseif(!$row.Existed){continue}
 if(!$Apply){Write-Host "Would restore $($row.Target)";continue}
 if($PSCmdlet.ShouldProcess($row.Target,'Restore prior configuration')){
  if($row.Existed){Copy-Item -LiteralPath $row.Before -Destination $row.Target -Force}
  else{Remove-Item -LiteralPath $row.Target}
 }
}
