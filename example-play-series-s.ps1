# ReVIctory, Series S (XSS) profile, with eikkapine's Series S tuning applied on top.
#
# eikkapine's launcher (victory.ini: Quality=Medium, Resolution=1080p, Console=Series S,
# FrameRate=Locked 30, Precompile=On) tuned the layer with ~105 VICTORY_* switches; this
# script carries the Series S ones over to ReVIctory and lets ReVIctory's own defaults
# (-Fast / -Stream / -SoftPages) do the rest.
#
# BASELINE (2026-12-02 02:0x): borderless full screen, 1080p picture centred in the 2560x1440 desktop.
# (FSR 4.1.2 where the SDK offers it) scales it to 1080p, ray tracing on, frame
# generation attempted on top of that upscaler.

$env:VICTORY_GAME_DIR      = 'E:\gta\GTA6.Xbox.v1.0.2.1-CYBERLEEK'
$env:VICTORY_CACHE_DIR     = 'E:\deepseek\ReVIctory-data\cache'
$env:VICTORY_DATA_DIR      = 'E:\deepseek\ReVIctory-data\data'
$env:VICTORY_FIDELITYFX_DIR = 'E:\deepseek\VIctory-AMD\fidelityfx'

$more = @{
    # PC FidelityFX upscaler at 1080p (720p -> 1080p), FSR 4.1.2 requested
    VICTORY_FSR_PC        = '1'
    VICTORY_FSR_4K        = '0'
    VICTORY_FSR_VERSION   = '4'
    VICTORY_FSR_FRAMEGEN  = '1'
    VICTORY_FRAMEGEN_HUDLESS = '1'

    # Series S display and frame cap (eikkapine: 1080p, locked 30)
    VICTORY_DISPLAY_MODE  = '1920x1080'
    VICTORY_FRAME_INTERVAL_MS = '33.333'

    # Graphics memory policy widened only (eikkapine's Series S values were
    # 1024/60/75/70 and left ~2 GB of the card's budget unused): keep more
    # textures resident, let new ones in up to 95% of the budget.
    VICTORY_BORDERLESS            = '1'
    VICTORY_TEXTURE_MAX          = '2048'
    VICTORY_TEXTURE_KEEP_PERCENT = '85'
    VICTORY_TEXTURE_ROOM_PERCENT = '95'
    VICTORY_VRAM_TARGET_PERCENT  = '90'
    VICTORY_CARD_WINDOWS_MB      = '768'
    VICTORY_CARD_WINDOWS_PERCENT = '80'
    VICTORY_HELPER_PRIORITY      = '0'
    VICTORY_THIN_THREADS         = '6'

    # input and diagnostics
    VICTORY_KBM_PC        = '1'
    VICTORY_FRAME_TIMES_FILE = 'E:\deepseek\revictory-xss-frames.csv'
    VICTORY_LOG_FILE      = 'E:\deepseek\revictory-xss.log'
}


& 'E:\deepseek\ReVIctory-main\scripts\play.ps1' `
    -Exe 'E:\gta\GTA6.Xbox.v1.0.2.1-CYBERLEEK\game_scarlett_master.exe' `
    -Console series-s `
    -RayTracing `
    -SkipIntro `
    -More $more




