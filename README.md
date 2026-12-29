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
- publishes `larp_runtime.dll` and `build-info.txt` as **LMB-0.9.1-PhotoStudio-runtime**.

It deliberately skips rebuilding shader assets: the existing 0.9.1 installation already has its matching shader files, and this patch changes runtime code only.

## Installing the artifact

Do not install an artifact unless the GitHub Actions run completed successfully. Close the game and LARP first. Back up the existing `tools/larp_runtime.dll` and `release-manifest.json` before replacing anything. The release manifest must be updated with the new DLL's SHA-256 and size; simply copying the DLL may fail the launcher's integrity check.

A successful compilation confirms that the code builds, not that Photo Studio has been verified in-game. Keep the backup until a screenshot has been successfully saved and checked.
