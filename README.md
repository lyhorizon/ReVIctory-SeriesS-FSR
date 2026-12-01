# ReVIctory patch: PC FSR at the title's own output (Series S, 720p → 1080p)

A one-hunk patch for [ReTerryDavis/ReVIctory](https://github.com/ReTerryDavis/ReVIctory) that
ports the `VICTORY_FSR_PC` path from [eikkapine/victory-amd](https://github.com/eikkapine/victory-amd),
so AMD's PC FidelityFX upscaler can replace the title's console upscaler at **any output size**
— including Series S at 1080p — instead of only through the 4K frontend.

## Why

ReVIctory's PC FSR support is tied to the 4K frontend (`fsr_4k.rs`, `VICTORY_FSR_4K`), and the
frame-generation gate requires it:

```
apps/victory/src/run.rs:56   "FSR 4K requires Series X mode"
crates/victory-gpu/src/framegen.rs:377  "no PC FSR upscaler (-Fsr3 or -Fsr4K, VICTORY_FSR_4K)"
```

Series S (720p render → 1080p output) therefore had no FSR and no frame generation.
eikkapine's fork has a second path: `VICTORY_FSR_PC=1` selects the host upscaler with
`fidelityfx::use_host_dir(dir)`, which registers the `fidelityfx` HLE module
(`crates/victory-hle/src/modules/mod.rs`, `if fidelityfx::serving()`); every call the title
makes to its console FidelityFX is then served by the PC upscaler at the title's own output
size, and frame generation gets the depth and motion vectors of that upscaling.

## The patch

`apps/victory/src/run.rs`, replacing the bare `if fsr.is_none() { without_upscaler(); }`:

```rust
// PC FSR at the title's own output size (VICTORY_FSR_PC=1), the path
// eikkapine's fork uses on Series S: the host upscaler serves the title's
// console FidelityFX in place, so 720p -> 1080p works and frame generation
// gets the depth and motion vectors of that upscaling.
let mut fsr_pc = false;
if fsr.is_none() && std::env::var_os("VICTORY_FSR_PC").is_some_and(|v| v == "1") {
    match cfg.fidelityfx_dir.as_deref() {
        Some(dir) => match victory_hle::modules::fidelityfx::use_host_dir(dir) {
            Ok(()) => {
                fsr_pc = true;
                println!(
                    "PC FSR       in place of the title's console FidelityFX ({})",
                    dir.display()
                );
            }
            Err(e) => tracing::warn!(
                error = %e,
                folder = %dir.display(),
                "VICTORY_FSR_PC=1 but the PC FSR upscaler could not be loaded: the title's own upscaling"
            ),
        },
        None => tracing::warn!(
            "VICTORY_FSR_PC=1 requires amd_fidelityfx_upscaler_dx12.dll: set VICTORY_FIDELITYFX_DIR or [paths].fidelityfx_dir to its folder"
        ),
    }
}
if fsr.is_none() && !fsr_pc {
    victory_hle::modules::fidelityfx::without_upscaler();
}
```

See `patch.diff` for the unified diff against `main`.

## Build (Windows)

```cmd
set PATH=<cargo bin>;%PATH%
set RUSTUP_HOME=<rustup home>
set CARGO_HOME=<cargo home>
rem TMP/TEMP must be writable, or link.exe fails with LNK1104
set TMP=E:\tmp
set TEMP=E:\tmp
call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvars64.bat"
cd /d <this repo>
cargo build --locked --profile diag -p victory --features diagnostics
```

The first build needs network for crates.io; later builds work with `CARGO_NET_OFFLINE=true`.

## Run (Series S, 1080p, ray tracing, frame generation)

```powershell
.\scripts\play.ps1 -Exe <game>\game_scarlett_master.exe -Console series-s -RayTracing -SkipIntro -More @{
    VICTORY_FSR_PC              = '1'
    VICTORY_FSR_4K              = '0'
    VICTORY_FSR_VERSION         = '4'
    VICTORY_FSR_FRAMEGEN        = '1'
    VICTORY_DISPLAY_MODE        = '1920x1080'
    VICTORY_FRAME_INTERVAL_MS   = '33.333'
    VICTORY_TEXTURE_MAX         = '1024'
    VICTORY_TEXTURE_KEEP_PERCENT= '60'
    VICTORY_TEXTURE_ROOM_PERCENT= '75'
}
```

`fidelityfx_dir` in `victory.toml` (or `VICTORY_FIDELITYFX_DIR`) must hold
`amd_fidelityfx_upscaler_dx12.dll` and, for frame generation,
`amd_fidelityfx_framegeneration_dx12.dll` from AMD's FidelityFX SDK 2.4.0.

## Measured (RX 7700 XT 12 GB, Ryzen 5 7500F, 32 GB, Windows 11)

```
FidelityFX: upscaler versions the SDK offers this adapter  offered=["4.1.2", "3.1.6", "2.3.4"]
FidelityFX: selected PC upscaler ... asked="FSR 4" version="4.1.2"
FidelityFX: upscaler context on the host provider="4.1.2" render=[1280, 720] output=[1920, 1080]
FidelityFX: frame generation loaded; the swap chain is made through it provider="3.1.6"
FidelityFX frame generation: 15 of 15 frames generated
the ray-tracing structure builder runs: all of its programs have host pipelines pipelines=53
```

Render 14–16 fps → about 30 fps presented with frame generation, 1080p picture, ray tracing on.

**Playable at a stable 30 fps, with well-rounded lighting.** The frame rate holds steady in
play, and the lighting (sun, sky, local lights, interiors) is rendered without missing passes
on this configuration.

## Known limitation

HUD-less capture does not trigger on this path (`0 of them with the HUD-less picture`), so the
HUD is interpolated and shows ghosting; the 4K frontend path is unaffected
(`10 of 10 frames generated, 10 of them with the HUD-less picture`). Two attempts to fix it
(unconditional `ui_part` tagging, wider `UI_COMPOSITE` name list) did not make the Series S
UI composite pipeline identifiable; both were reverted.

## License

Same as the upstream project: GPL-3.0-or-later. No game files are included.
