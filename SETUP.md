# Setup and rollback

## Windhawk
Install official [Taskbar Styler](https://windhawk.net/mods/windows-11-taskbar-styler) **1.11.2**, [Taskbar Height and Icon Size](https://windhawk.net/mods/taskbar-icon-size) **1.3.11** and [Start Menu Styler](https://windhawk.net/mods/windows-11-start-menu-styler) **1.8**. Back up each existing textual-mode configuration; paste the corresponding YAML from `config/windhawk/`. Apply each separately. The native taskbar remains 32px and handles app switching/tray. Do not install the incompatible Explorer Styler on build 22621.1344.

## YASB
Copy `config/yasb/config.yaml`, `styles.css` to the active data directory (usually `%USERPROFILE%\.config\yasb`). Enable one YASB startup entry and reload the provider normally. Check top reservation 22px, native bottom 32px, F11 hides top bar; normal maximize should respect it. This portable menu uses native actions only. No legacy Zebar, Layer, or private Studio commands.

## Rainmeter
Copy `config/rainmeter/Apprentice/` into active Skins directory; refresh list and load Clock and ClearMind. Do not replace Rainmeter.ini. ClearMind is click-through and desktop-level; original 307×299 placement at x807/y386 on 1920×1080. Recenter for another monitor using Rainmeter Manage. Set desktop background #262626; art itself is transparent on an opaque graphite skin. Unload only the new skins to roll back.

## Flow Launcher
Copy `config/flow-launcher/Apprentice.xaml` to the active Themes directory; select Apprentice in Settings. Set Alt+Space and Program/local application source, with Start Menu source enabled if desired. Keep history and all other plugins/settings. No history or machine-specific settings included.

## Nilesoft
Install according to [official instructions](https://nilesoft.org/docs), after reviewing registration/restart requirements. Copy `config/nilesoft/shell.nss` to the registered provider directory after backing it up. Use Ctrl+right-click refresh where supported. Never replace provider DLLs. Restore prior shell.nss to undo.

## WinPaletter
Open `config/winpaletter/Apprentice-WinPaletter-App-only.wpth` using 1.1.0.0. It is a prepared **app-only, loaded but not visually applied** profile. Only apply **WinPaletter application theme** in its own aspect. Never use global Apply this theme. The global Windows color profile is deliberately omitted.

## CMD and PowerShell
Copy `config/terminals/` to a normal user-owned directory (`Install.ps1` uses %LOCALAPPDATA%\CleanMind\Terminals by default). Create dedicated shortcuts yourself:
- CMD target: `%SystemRoot%\System32\cmd.exe /D /K ""<absolute terminal dir>\Welcome-CMD.cmd""`
- PowerShell target: `%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe -NoLogo -NoExit -File "<absolute terminal dir>\Welcome.ps1" -Shell PowerShell`
- Start in your user directory. In the shortcut's Properties choose Consolas, solid background RGB 38/38/38, text RGB 188/188/188, bright green RGB 135/175/135, dark cyan RGB 95/135/135, bright cyan RGB 95/175/175. Set opacity to 100%. These shortcut color overrides are manual; the scripts do not modify global shell configuration. Preserve normal profiles and existing history. Open the new shortcut to see live system information. Remove only created shortcuts for rollback. No WezTerm/LayerFetch configuration bundled, because the separate working integration depends on additional external assets and programs.

## Optional Explorer helper
Source only `config/explorer/Apprentice-Folders.cs`. Audit/compile with the existing Windows .NET Framework C# compiler using `/target:winexe /reference:System.Windows.Forms.dll /out:Apprentice-Folders.exe`; no binary is shipped or compiled automatically. Running targets only Explorer CabinetWClass folder windows and sets native DWM corner/backdrop, with original values journaled. Run the same helper with `restore` while active to restore. This does not inject DLLs, restyle the Explorer interior, or replace icons. Do not use if your build lacks supported DWM attributes.

## Rollback
Use the installer manifest to restore copied files, only if they still match installed hashes. Re-select prior provider themes and unload new skins. Windhawk and WinPaletter changes are manual; restore your prior settings individually. No personal files, histories, global registry profile or protected system files should be included.
