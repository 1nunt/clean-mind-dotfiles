<div align="center">
  <img src="assets/clean-mind.png" width="220" alt="Clean Mind artwork" />
  <h1>clean mind</h1>
  <p><code>windows dotfiles · apprentice inspired</code></p>
  <p>A quiet Windows desktop: solid graphite, muted colors, square geometry, and a minimal terminal.</p>
  <p><a href="#preview">Preview</a> · <a href="#quick-start">Install</a> · <a href="#components">Components</a> · <a href="#compatibility">Compatibility</a></p>
</div>

## Preview

![Clean Mind desktop, captured on the reference Windows setup](assets/preview.png)

The screenshot is the real reference desktop, not a mockup. The repository is a portable subset of that setup. Results vary by Windows version, provider version and scaling.

## Design

| Role | Color |
|---|---|
| Canvas | `#262626` |
| Secondary / elevated | `#1C1C1C` / `#303030` |
| Border / separator | `#101010` / `#444444` |
| Text | `#BCBCBC` |
| Secondary / subtle | `#929292` / `#6C6C6C` |
| Green / blue / cyan | `#87AF87` / `#5F87AF` / `#5F8787` |
| Red / orange | `#AF5F5F` / `#FF8700` |

Consolas, opaque surfaces, square geometry, no decorative animation. Native Windows shell stays in place.

## Quick start

1. Check Windows build, display scaling and existing customization apps. Install the pinned providers from their official releases below. Avoid silently upgrading or disabling security; other versions are untested.
2. [Download ZIP](https://github.com/1nunt/clean-mind-dotfiles/archive/refs/heads/main.zip) or clone this repository.
3. Inspect the copy plan: `powershell -NoProfile -File .\Install.ps1`. Missing provider directories stop the plan rather than installing or elevating. For portable installations pass the actual config paths, e.g. `-YasbDir`, `-RainmeterSkins`, `-FlowThemes`, `-TerminalDir`. Use `-Components YASB,Rainmeter,Flow,Terminals` or individual selections. Nilesoft is opt-in and requires `-NilesoftDir`.
4. Add `-Apply` to copy the selected files and create a backup manifest. No provider is launched, stopped, installed, or registered; no registry or startup writes. Activate manually following [Setup](SETUP.md). The installer copy/backup/rollback was tested in temporary directories only, not on a second fresh desktop.
5. Set the wallpaper to a solid `#262626` (RGB 38,38,38) yourself. Open each provider, activate its config, and confirm the visual result.
6. Roll back using `Rollback.ps1 -Manifest <path printed by installer> -Apply`. Without `-Apply` it only previews. Modified files are skipped.

## Components

| Provider | Tested version / download | Purpose |
|---|---|---|
| [Windhawk](https://github.com/ramensoftware/windhawk/releases/tag/v1.7.3) | 1.7.3 | Native taskbar and Start |
| [YASB Reborn](https://github.com/amnweb/yasb/releases/tag/v1.8.7) | 1.8.7 | 22px top bar, metrics, clock |
| [Rainmeter](https://github.com/rainmeter/rainmeter/releases/tag/v5.0.0.5385) | 5.0.0.5385 | Clock, central artwork |
| [Flow Launcher](https://github.com/Flow-Launcher/Flow.Launcher/releases/tag/v2.1.4) | 2.1.4 | Local search and theme |
| [Nilesoft Shell](https://nilesoft.org/download) | 1.9.18 | Context menus |
| [WinPaletter](https://github.com/Abdelrhman-AK/WinPaletter/releases/tag/v1.1.0.0) | 1.1.0.0 | Optional app-only theme profile |
| [WezTerm](https://github.com/wezterm/wezterm/releases/tag/20240203-110809-5046fc22) | optional | Separate terminal provider |
| [LayerFetch](https://github.com/1nunt/LayerFetch) | optional external | Independent dynamic wallpaper-aware terminal |

No third-party binaries are redistributed. Portable/normal provider layouts differ.

## Compatibility

Reference: Windows 11 Pro 22H2 x64 build 22621.1344 (X-Lite Atomic 11), 1920×1080 at 100%. Other builds, GPUs, and display scales are untested. This is a dotfiles project, not a Windows installation image or shell replacement. Review current Windows support and security before choosing a base OS.

- Explorer Styler does not work on this reference build's WinUI 2 Explorer ([upstream issue #2465](https://github.com/ramensoftware/windhawk-mods/issues/2465)). Optional source helper only adjusts native corners/backdrop. No full redesign or icon replacement.
- Full system-wide WinPaletter apply, arbitrary shadow injection, and all system icons were not validated. No protected files are replaced or game, audio, Vanguard or security settings changed.
- Native Alt+Tab is not replaced. Legacy private Zebar panel, Layer and Studio menu commands were removed from the portable YASB export; native Task Manager and Settings are provided instead.
- The fixed welcome is for dedicated CMD/PowerShell shortcuts; direct shell launches retain normal behavior. LayerFetch remains separate and is not redistributed.

## Credits

- [Apprentice by Romain Lafourcade](https://github.com/romainl/Apprentice), [MIT license and original notice](APPRENTICE-LICENSE.txt), inspired by Sorcerer by Jeet Sukumaran. Palette and visual influence only.
- [Visual reference](https://www.reddit.com/r/unixporn/comments/12egic7/).
- Provider and mod authors retain their original licenses. The central artwork was supplied by the repository owner and adapted with AI; original artist/source and redistribution license remain unconfirmed. The screenshot and artwork are not granted reuse rights by this repository.

## PT-BR

Baixe o ZIP, instale as versões indicadas, confira o plano, salve backups e aplique uma parte de cada vez. Outras builds podem exigir ajustes. O projeto não substitui o Explorer nem modifica segurança, jogos ou áudio. Fundo sólido: `#262626`.
