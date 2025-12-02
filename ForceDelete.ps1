<#
.SYNOPSIS
    强力文件删除工具 - 快速删除大量文件和文件夹
    
.DESCRIPTION
    使用系统命令快速删除顽固文件夹
    
.PARAMETER Path
    要删除的文件或文件夹路径
    
.PARAMETER Force
    强制删除，不询问确认
    
.EXAMPLE
    .\ForceDelete.ps1 -Path "C:\SomeFolder"
    
.NOTES
    作者: Ethan @ SGSYEN
    版本: 1.0
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$Path,
    
    [switch]$Force
)

# 获取绝对路径
$fullPath = Resolve-Path $Path -ErrorAction SilentlyContinue

if (-not $fullPath) {
    Write-Host "错误: 路径不存在: $Path" -ForegroundColor Red
    exit 1
}

$item = Get-Item $fullPath

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  🗑️  强力删除工具" -ForegroundColor Yellow
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

Write-Host "目标: " -NoNewline
Write-Host $fullPath -ForegroundColor Yellow
Write-Host "类型: " -NoNewline
Write-Host $(if ($item.PSIsContainer) { "文件夹" }else { "文件" }) -ForegroundColor Cyan

if ($item.PSIsContainer) {
    Write-Host ""
    Write-Host "正在计算大小..." -ForegroundColor Gray
    
    $stats = Get-ChildItem $fullPath -Recurse -Force -ErrorAction SilentlyContinue | 
    Measure-Object -Property Length -Sum
    
    $sizeGB = [math]::Round($stats.Sum / 1GB, 2)
    $sizeMB = [math]::Round($stats.Sum / 1MB, 2)
    $count = $stats.Count
    
    Write-Host "文件数: " -NoNewline
    Write-Host "$count 个文件" -ForegroundColor Yellow
    Write-Host "大小: " -NoNewline
    if ($sizeGB -gt 0.1) {
        Write-Host "$sizeGB GB" -ForegroundColor Yellow
    }
    else {
        Write-Host "$sizeMB MB" -ForegroundColor Yellow
    }
}

Write-Host ""

if (-not $Force) {
    Write-Host "⚠️  警告: 此操作不可恢复！" -ForegroundColor Red
    Write-Host ""
    $confirm = Read-Host "确认删除？(输入 YES 继续)"
    
    if ($confirm -ne "YES") {
        Write-Host "已取消删除。" -ForegroundColor Yellow
        exit 0
    }
}

Write-Host ""
Write-Host "开始删除..." -ForegroundColor Cyan

try {
    if ($item.PSIsContainer) {
        # 使用 robocopy 清空技巧（最快的删除方法）
        Write-Host "  使用快速删除技术..." -ForegroundColor Gray
        
        # 创建空临时文件夹
        $emptyDir = Join-Path $env:TEMP "empty_$(Get-Random)"
        New-Item -ItemType Directory -Path $emptyDir -Force | Out-Null
        
        # 用空文件夹"镜像"到目标文件夹（相当于清空）
        robocopy $emptyDir $fullPath /MIR /NFL /NDL /NJH /NJS /nc /ns /np | Out-Null
        
        # 删除空文件夹
        Remove-Item $emptyDir -Force -ErrorAction SilentlyContinue
        
        # 最后删除主文件夹
        Remove-Item $fullPath -Force -Recurse -ErrorAction Stop
    }
    else {
        # 删除单个文件
        Remove-Item $fullPath -Force -ErrorAction Stop
    }
    
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host "  ✅ 删除成功！" -ForegroundColor Green
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
    Write-Host ""
    
}
catch {
    Write-Host ""
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host "  ❌ 删除失败！" -ForegroundColor Red
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Red
    Write-Host ""
    Write-Host "错误: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "建议:" -ForegroundColor Yellow
    Write-Host "  1. 以管理员身份运行 PowerShell" -ForegroundColor Gray
    Write-Host "  2. 关闭可能占用文件的程序" -ForegroundColor Gray
    Write-Host "  3. 使用文件资源管理器手动删除" -ForegroundColor Gray
    Write-Host ""
    exit 1
}
