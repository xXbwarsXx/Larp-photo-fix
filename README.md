# LARP More Better 0.9.1 – Photo Studio runtime patch

This repository builds the Photo Studio source port as a Windows x64 DLL on a temporary GitHub-hosted Windows runner. Your own PC does not need Rust, Cargo, Visual Studio, MSVC, or the Windows SDK installed.

## Source and patch

- Upstream source: [larp-more-better/larp-more-better](https://github.com/larp-more-better/larp-more-better), pinned to tag `v0.9.1`.
- Local patch: `.github/patches/photo-studio.patch.zip.b64`. It contains a compressed unified diff made against the 0.9.1 source archive.
- The workflow checks that the patch applies cleanly before building.

The source ZIP and patch ZIP do **not** need to be uploaded to this repository. The workflow checks out the public upstream source itself and keeps the compact patch in this repository.

## Run the build

1. Open the **Actions** tab.
2. Select **Build LMB 0.9.1 Photo Studio runtime**.
3. Choose **Run workflow**.

A push that changes the workflow or patch file also starts a build.

The workflow:
- checks out the official source at `v0.9.1`;
- verifies and applies the Photo Studio patch;
- installs Rust 1.98.1 on the disposable Windows runner;
- builds only the `larp_runtime.dll` library with the release `dist` profile and x86-64-v3 target;
- publishes the DLL, build metadata, and safe install/rollback scripts as **LMB-0.9.1-PhotoStudio-runtime**.

It deliberately skips rebuilding shader assets: the existing 0.9.1 installation already has its matching shader files, and this patch changes runtime code only. The hosted runner uses LMB's supported pure-Rust `opus-pure` fallback because the optional native Opus build fails to resolve a vendored SSE header. This affects the optional Opus audio-decoder backend, not the Photo Studio capture implementation.

## Installing the artifact

After a successful build, download and extract the artifact ZIP. It contains:
- `larp_runtime.dll`
- `build-info.txt`
- `Install-PhotoStudioPatch.ps1`
- `Restore-PhotoStudioPatch.ps1`

Close GTA 6 and the LARP launcher, open PowerShell in the extracted artifact folder, then run (replace the installation path):

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Install-PhotoStudioPatch.ps1 -InstallPath 'D:\Games\LarpMoreBetter-0.9.1' -ArtifactPath (Get-Location).Path
```

The installer checks the LMB version, verifies the artifact against its SHA-256 and size metadata, checks the currently installed DLL against its manifest entry, creates timestamped backups, replaces only `tools/larp_runtime.dll`, and updates that DLL's SHA-256 and size in `release-manifest.json`. It does not replace the launcher, HAL, shader files, or other components.

To roll back, close the game and launcher and run from the same extracted folder:

```powershell
.\Restore-PhotoStudioPatch.ps1 -InstallPath 'D:\Games\LarpMoreBetter-0.9.1'
```

A successful compilation confirms that the code builds, not that Photo Studio has been verified in-game. Keep the backup until a screenshot has been successfully saved and checked.
