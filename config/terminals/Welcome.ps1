param([ValidateSet('PowerShell','CMD')][string]$Shell='PowerShell')
# Interactive shortcut startup only; no global profile/AutoRun/Layer interaction.
if([Console]::IsOutputRedirected -or [Console]::IsInputRedirected){return}
try {
  if($Shell -eq 'CMD'){
    if(-not ('ApprenticeConsoleVt' -as [type])){
      Add-Type -TypeDefinition @"
using System;using System.Runtime.InteropServices;
public static class ApprenticeConsoleVt {
 [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
 [DllImport("kernel32.dll")] static extern bool GetConsoleMode(IntPtr h,out uint m);
 [DllImport("kernel32.dll")] static extern bool SetConsoleMode(IntPtr h,uint m);
 public static bool Enable(){uint m;var h=GetStdHandle(-11);return GetConsoleMode(h,out m)&&SetConsoleMode(h,m|4);}
}
"@
    }
    [void][ApprenticeConsoleVt]::Enable()
  }
  $cv=Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' -ErrorAction Stop
  $cpu=(Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0' -ErrorAction Stop).ProcessorNameString.Trim()
  $boot=(Get-CimInstance Win32_OperatingSystem -ErrorAction Stop).LastBootUpTime
  $up=(Get-Date)-$boot
  $upText=('{0} h {1:00} min' -f [int][Math]::Floor($up.TotalHours),$up.Minutes)
  $edition = if([int]$cv.CurrentBuild -ge 22000){'Windows 11'}else{'Windows 10'}
  $shellText=if($Shell -eq 'CMD'){'CMD'}else{"PowerShell $($PSVersionTable.PSVersion.Major).$($PSVersionTable.PSVersion.Minor)"}
  $details=@("$env:USERNAME@$env:COMPUTERNAME","$edition  $($cv.DisplayVersion)","Build $($cv.CurrentBuild).$($cv.UBR)",$shellText,$cpu,$upText)
  [Console]::BackgroundColor=[ConsoleColor]::Black
  [Console]::ForegroundColor=[ConsoleColor]::Gray
  [Console]::Clear()
  1..5|ForEach-Object{[Console]::WriteLine()}
  $block=([string][char]0x2588)*6
  $bullet=[string][char]0x25A0
  for($i=0;$i -lt 7;$i++){
    [Console]::Write('        ')
    if($i -ne 3){
      [Console]::ForegroundColor=[ConsoleColor]::Green
      [Console]::Write($block+' '+$block)
    }else{[Console]::Write('             ')}
    [Console]::Write('     ')
    if($i -eq 0){[Console]::ForegroundColor=[ConsoleColor]::DarkCyan;[Console]::Write($details[0])}
    elseif($i -lt $details.Count){
      [Console]::ForegroundColor=[ConsoleColor]::Green;[Console]::Write($bullet+' ')
      [Console]::ForegroundColor=[ConsoleColor]::Gray;[Console]::Write($details[$i])
    }
    [Console]::WriteLine()
  }
  [Console]::ForegroundColor=[ConsoleColor]::Gray
}catch{
  # Leave a working shell even if a system-information source is unavailable.
  [Console]::ForegroundColor=[ConsoleColor]::Gray
}
if($Shell -eq 'PowerShell'){
  function global:prompt {
    $p=$executionContext.SessionState.Path.CurrentLocation.Path
    $h=$HOME
    if($p -eq $h){$label='~'}
    elseif($p.StartsWith($h+'\',[StringComparison]::OrdinalIgnoreCase)){$label='~'+$p.Substring($h.Length)}
    else{$label=$p}
    Write-Host ('   '+$label) -ForegroundColor DarkCyan
    Write-Host ([string][char]0x276F) -ForegroundColor Cyan -NoNewline
    return ' '
  }
}