# 🚀 SGSCleaner 项目移动脚本

<#
.SYNOPSIS
    将 SGSCleaner 从 Nine Heavens 移动到 00_Code 独立目录
    
.DESCRIPTION
    此脚本会：
    1. 创建目标目录
    2. 复制所有文件
    3. 验证完整性
    4. 删除源目录
    
.NOTES
    请以管理员身份运行
#>

# 源路径和目标路径
$sourcePath = "C:\Users\Ethan\Dropbox\00_Code\Nine Heavens\SGSCleaner"
$targetPath = "C:\Users\Ethan\Dropbox\00_Code\SGSCleaner"

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  🚀 SGSCleaner 项目移动工具" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

Write-Host "源路径: " -NoNewline
Write-Host $sourcePath -ForegroundColor Yellow
Write-Host "目标路径: " -NoNewline
Write-Host $targetPath -ForegroundColor Green
Write-Host ""

# 检查源路径要存在
if (-not (Test-Path $sourcePath)) {
    Write-Host "❌ 错误: 源路径不存在！" -ForegroundColor Red
    exit 1
}

# 检查目标路径是否已存在
if (Test-Path $targetPath) {
    Write-Host "⚠️  警告: 目标路径已存在！" -ForegroundColor Yellow
    $confirm = Read-Host "是否覆盖？(y/n)"
    if ($confirm -ne 'y') {
        Write-Host "已取消移动操作。" -ForegroundColor Yellow
        exit 0
    }
}
else {
    # 创建目标目录
    Write-Host "📁 创建目标目录..." -ForegroundColor Cyan
    New-Item -ItemType Directory -Path $targetPath -Force | Out-Null
}

# 复制文件
Write-Host "📦 正在复制文件..." -ForegroundColor Cyan

try {
    Copy-Item -Path "$sourcePath\*" -Destination $targetPath -Recurse -Force
    Write-Host "✅ 文件复制完成！" -ForegroundColor Green
}
catch {
    Write-Host "❌ 复制失败: $_" -ForegroundColor Red
    exit 1
}

# 验证文件
Write-Host "🔍 验证文件完整性..." -ForegroundColor Cyan

$sourceFiles = Get-ChildItem -Path $sourcePath -Recurse -File
$targetFiles = Get-ChildItem -Path $targetPath -Recurse -File

if ($sourceFiles.Count -eq $targetFiles.Count) {
    Write-Host "✅ 文件数量一致: $($sourceFiles.Count) 个文件" -ForegroundColor Green
}
else {
    Write-Host "⚠️  警告: 文件数量不一致！" -ForegroundColor Yellow
    Write-Host "   源文件: $($sourceFiles.Count)" -ForegroundColor Gray
    Write-Host "   目标文件: $($targetFiles.Count)" -ForegroundColor Gray
}

# 询问是否删除源目录
Write-Host ""
Write-Host "⚠️  删除源目录？" -ForegroundColor Yellow
$confirm = Read-Host "确认删除源目录？(输入 YES 继续)"

if ($confirm -eq "YES") {
    Write-Host "🗑️  正在删除源目录..." -ForegroundColor Cyan
    
    try {
        Remove-Item -Path $sourcePath -Recurse -Force
        Write-Host "✅ 源目录已删除！" -ForegroundColor Green
    }
    catch {
        Write-Host "⚠️  警告: 删除失败: $_" -ForegroundColor Yellow
        Write-Host "   请手动删除源目录" -ForegroundColor Gray
    }
}
else {
    Write-Host "ℹ️  保留源目录，请手动删除" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  ✅ 移动完成！" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "新位置: $targetPath" -ForegroundColor Green
Write-Host ""

# 打开新位置
$openFolder = Read-Host "是否打开新位置？(y/n)"
if ($openFolder -eq 'y') {
    explorer $targetPath
}
