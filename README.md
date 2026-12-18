# Native Clipboard · WinRust

[Русский](README.ru.md) · [Latest release](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest) · [Issues](https://github.com/mirsup/WinRust-Native-Clipboard/issues)

Press **Win + V** to open Windows clipboard history instead of WinRust's text menu. Windows itself handles history, images, pinned items and paste. The helper never opens, reads, clears, saves or uploads your clipboard.

**Tested:** Windows 11 x64 with WinRust 0.8.4. **Windows 10 version 1809+ x64 is expected to work but has not been tested.** Microsoft introduced [CoreInputView.TryShow](https://learn.microsoft.com/uwp/api/windows.ui.viewmanagement.core.coreinputview.tryshow) in 1809. API availability alone does not guarantee that the panel works without Explorer.

### Before you start

Enable **Settings → System → Clipboard → Clipboard history**. Run WinRust topbar. Press Win + V, select an item and verify that it pastes into the original window. Test again after 30 seconds. Other shortcuts, including Ctrl + V, are not remapped.

### What runs

A native C helper uses a Windows low-level keyboard hook for this one shortcut when the WinRust `topbar` window exists. It forwards unrelated input without storing it. It re-arms the handler on a Windows-key press because topbar refreshes its own shortcut handler. A separate thread asks Windows to show `CoreInputViewKind.Clipboard` (5). It does not disable WinRust's own clipboard listener.

`NativeWinV.exe --show` requests the panel once without binding a key. `--stop` stops the background copy. If the one-shot call works but the hotkey does not, check conflicting shortcut managers, privilege levels and the WinRust version.

## Install — choose one method

### Single-file mod (online, optional)

Save [native-win-v.txt](https://raw.githubusercontent.com/mirsup/WinRust-Native-Clipboard/main/store/native-win-v.txt) in `%APPDATA%\WinRust\mods\`, then sign out and back in. Do not overwrite an existing mod. This is a proposed catalog entry, not an official WinRust endorsement.

The [PowerShell command](store/bootstrap.ps1) asks before downloading the unsigned **NativeWinV.exe v1.0.0** from GitHub Releases. No is the default. It checks a pinned SHA-256 before installing and before each launch. A matching cached EXE runs offline; an unexpected file is neither run nor replaced. No automatic upgrades. To remove it, delete the mod, stop the helper (`--stop`) and remove `%LOCALAPPDATA%\WinRust\NativeWinV\NativeWinV.exe` if installed this way. Pinning protects against changed assets, not a malicious mod or publisher.

### Offline mod bundled in the ZIP

1. Download **`WinRust-Native-Clipboard-windows-x64.zip`** and `SHA256SUMS.txt` from [Releases](https://github.com/mirsup/WinRust-Native-Clipboard/releases/latest). Compare `Get-FileHash .\WinRust-Native-Clipboard-windows-x64.zip` with the SHA-256 listed for that ZIP. Do not use GitHub's *Source code* archive for installation.
2. Extract the ZIP, review the scripts, and run `./install.ps1` from PowerShell in the extracted folder as your normal Windows user. No administrator access or online installer is required. The EXE is not code-signed.
3. The script copies `NativeWinV.exe` to `%LOCALAPPDATA%\WinRust\NativeWinV\`, installs the [startup mod](mod/native-win-v.txt) at `%APPDATA%\WinRust\mods\native-win-v.txt` and starts the helper. WinRust's `rs-launcher` starts it on future logins.

**Manual installation:** copy the EXE and mod to those two locations, then run the EXE once. Create the directories if needed. The `.txt` file by itself does not contain, download or compile the executable. `-CompanionOnly` installs only the EXE if you manage the mod separately. `-NoStart` skips the first launch.

**Remove or upgrade:** run `./uninstall.ps1` from the same extracted ZIP before installing another version. Use `-CompanionOnly` again if appropriate. Removing just the mod stops future autostart, not a running helper. The scripts refuse to replace or delete different files. WinRust itself is not patched.

### Optional: Win + V over elevated windows (offline ZIP, v1.1.0+)

If Win + V works in ordinary apps but opens the wrong panel over an elevated app or WinRust Start, Windows integrity levels may be the reason. This setup worked on Windows 11 with WinRust 0.8.4. It cannot guarantee local shortcuts while a remote client captures input.

1. Remove the previous startup mod and exit the helper. Do **not** combine the two modes. Verify the release ZIP and review `elevated.ps1` before proceeding. The helper is unsigned; this option gives the keyboard listener administrator rights.
2. In the extracted folder, open **64-bit Windows PowerShell 5.1 as administrator**, using your own account. Run `./elevated.ps1 -Sha256 EXE_HASH` with the 64 hex characters for **NativeWinV.exe**, not the ZIP, from the same release's `SHA256SUMS.txt`. Add `-WhatIf` to preview.
3. The installer copies verified bytes to a protected per-account folder in Program Files and creates one visible, interactive sign-in task at highest user privileges (not SYSTEM). No downloads or stored password. It starts immediately.
4. To remove this mode, run `./elevated.ps1 -Remove` from the same elevated shell. Then reinstall the regular mod if desired. The online mod is a separate, standard-user option pinned to v1.0.0.

## Build and verify

With MinGW-w64, run `CC=gcc bash ./build.sh` in MSYS2 UCRT64 or `sh ./build.sh` on Linux with `x86_64-w64-mingw32-gcc`. The result is `build/NativeWinV.exe`. On Windows run `./scripts/package.ps1` then `./scripts/test.ps1` to test the ZIP in a temporary profile without launching the helper. [Actions](https://github.com/mirsup/WinRust-Native-Clipboard/actions) builds on pushes to `main` and on PRs. A `v*` tag publishes the ZIP, EXE and SHA-256 checksums. CI does not test an interactive WinRust session.

Independent companion for [WinRust](https://github.com/Lemxy/WinRust), not an official component. [MIT](LICENSE). Other companions: [Native Snipping Tool](https://github.com/mirsup/WinRust-Native-Snipping-Tool) · [PWA Icons](https://github.com/mirsup/WinRust-PWA-Icons).
