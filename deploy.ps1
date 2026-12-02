# Personal Workbench - DELL-7480 usage machine one-click updater (v5)
# bat 启动器会以 UTF-8 BOM 读取本脚本，中文路径在任何代码页下都正确
# v5 (2026-12-02): 文档同步目标改为 生活 文件夹下的正式笔记（带 .md），
#                  不再生成根目录无扩展名副本；首次运行自动迁移 安排 下的旧名文档
[Console]::OutputEncoding = [System.Text.Encoding]::GetEncoding(936)
$ErrorActionPreference = "Stop"
$SHARE   = "Y:\Obsidian插件同步\个人工作台"
$DST     = "D:\Obsidian\Second Brain\.obsidian\plugins\personal-workbench"
$VAULT   = "D:\Obsidian\Second Brain"
$DOCDIR  = Join-Path $VAULT "生活"
$DOCDST  = Join-Path $DOCDIR "Obsidian个人工作台，插件开发与发布标准操作文档.md"
$DOCSRC  = "$SHARE\docs\Obsidian个人工作台，插件开发与发布标准操作文档.md"
$DOCLEG  = Join-Path $VAULT "安排\个人工作台插件开发与发布标准操作文档.md"
$DOCROOT = Join-Path $VAULT "Obsidian个人工作台，插件开发与发布标准操作文档"

if (-not (Test-Path "$SHARE\dist\main.js")) {
    Write-Host "[ERROR] 共享目录没有新版本，请先在 Win10-LB 运行 build-push.bat" -ForegroundColor Red
    Read-Host "按回车退出"; exit 1
}

Write-Host "[1/3] 复制插件文件..."
Copy-Item "$SHARE\dist\main.js" $DST -Force
Copy-Item "$SHARE\dist\styles.css" $DST -Force
Copy-Item "$SHARE\dist\manifest.json" $DST -Force
if (Test-Path "$SHARE\dist\versions.json") { Copy-Item "$SHARE\dist\versions.json" $DST -Force }
Write-Host "      data.json 已保留；versions.json 已更新"

Write-Host "[2/3] 同步文档..."
if (Test-Path $DOCSRC) {
    if (-not (Test-Path $DOCDIR)) { New-Item -ItemType Directory -Path $DOCDIR -Force | Out-Null }
    if ((Test-Path $DOCLEG) -and -not (Test-Path $DOCDST)) { Move-Item $DOCLEG $DOCDST -Force }
    Copy-Item $DOCSRC $DOCDST -Force
    Write-Host ("      已同步: " + $DOCDST)
    Write-Host ("      大小: " + (Get-Item $DOCDST).Length + "B")
} else {
    Write-Host "      [WARN] 共享 docs 缺失，跳过文档同步" -ForegroundColor Yellow
}
if (Test-Path $DOCROOT) {
    Remove-Item $DOCROOT -Force
    Write-Host "      已清理根目录无扩展名旧副本"
}

Write-Host "[3/3] 完成！重启 Obsidian（或 Ctrl+P - reload app）加载新版本" -ForegroundColor Green
Read-Host "按回车退出"