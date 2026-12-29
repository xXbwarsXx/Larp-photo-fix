# LARP More Better 0.9.1 – Photo Studio build

This repository builds the Photo Studio source port on a temporary GitHub-hosted Windows runner. No Rust, Visual Studio, MSVC or Windows SDK installation is needed on your PC.

## Required input archives

Upload these two ZIP files to the **repository root** (same level as this README):

1. `larp-more-better-0.9.1-source.zip` – the LARP More Better 0.9.1 source archive.
2. `LMB-0.9.1-PhotoStudio-Port.zip` – the Photo Studio patch archive.

Keep the filenames exact. Do not upload the already-installed game/runtime package in place of the source archive.

## Run the build

After both ZIP files are committed, open **Actions → Build LARP Photo Studio patch → Run workflow**. A push of either ZIP also triggers the workflow.

The workflow extracts the source, overlays the patch files, installs Rust 1.98.1 on the temporary Windows runner, and runs:

```powershell
cargo build --profile dist --locked --target x86_64-pc-windows-msvc -p larp
```

If successful, it publishes the file `larp_runtime.dll` as the artifact **LMB-0.9.1-PhotoStudio-runtime**.

## Important

A successful compilation does not yet prove the in-game Photo Studio works. Keep a backup of your installed runtime and manifest, and test the artifact on a copy or after backing up the original files. Do not replace the installed DLL until the build succeeds and the output has been checked.
