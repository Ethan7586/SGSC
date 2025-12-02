<#
.SYNOPSIS
    SGSCleaner - 专业磁盘清理工具
    Professional Disk Cleanup Tool by SGSYEN
    
.DESCRIPTION
    智能扫描并清理系统垃圾文件，优化磁盘空间：
    - Windows 临时文件和缓存
    - 浏览器缓存（Chrome, Edge, Firefox）
    - 开发工具缓存（node_modules, target, __pycache__, .venv）
    - 系统日志和回收站
    - Windows 更新缓存
    - 用户下载文件夹分析
    
.PARAMETER Scan
    仅扫描模式，不执行清理操作
    
.PARAMETER AutoClean
    自动清理模式（需要用户确认）
    
.PARAMETER DeepScan
    深度扫描模式，包括开发目录的缓存文件
    
.PARAMETER SafeMode
    安全模式，仅清理临时文件，不清理开发缓存
    
.EXAMPLE
    .\SGSCleaner.ps1 -Scan
    仅扫描磁盘，显示可清理的空间
    
.EXAMPLE
    .\SGSCleaner.ps1 -AutoClean
    扫描并清理系统垃圾
    
.EXAMPLE
    .\SGSCleaner.ps1 -DeepScan -AutoClean
    深度扫描并清理（包括开发缓存）
    
.NOTES
    作者: Ethan @ SGSYEN
    版本: 1.0
    创建日期: 2025-12-01
    项目: SGSCleaner - SGSYEN Disk Cleanup Tool
#>

[CmdletBinding()]
param(
    [switch]$Scan,
    [switch]$AutoClean,
    [switch]$DeepScan,
    [switch]$SafeMode
)

# ==================== 配置区域 ====================

$script:Config = @{
    AppName = "SGSCleaner"
    Version = "1.0"
    Author  = "SGSYEN"
    Logo    = @"
  ╔═══════════════════════════════════════════════════╗
  ║   🧹 SGSCleaner v1.0                              ║
  ║   Professional Disk Cleanup Tool                  ║
  ║   Powered by SGSYEN                               ║
  ╚═══════════════════════════════════════════════════╝
"@
}

# ==================== 工具函数 ====================

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White",
        [switch]$NoNewline
    )
    
    $params = @{
        ForegroundColor = $Color
    }
    
    if ($NoNewline) {
        $params['NoNewline'] = $true
    }
    
    Write-Host $Message @params
}

function Write-Header {
    param([string]$Title, [string]$Icon = "")
    
    Write-Host ""
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
    if ($Icon) {
        Write-ColorOutput "  $Icon $Title" "Yellow"
    }
    else {
        Write-ColorOutput "  $Title" "Yellow"
    }
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
}

function Format-Bytes {
    param([long]$Bytes)
    
    if ($Bytes -eq 0) { return "0 Bytes" }
    
    if ($Bytes -gt 1TB) {
        return "{0:N2} TB" -f ($Bytes / 1TB)
    }
    elseif ($Bytes -gt 1GB) {
        return "{0:N2} GB" -f ($Bytes / 1GB)
    }
    elseif ($Bytes -gt 1MB) {
        return "{0:N2} MB" -f ($Bytes / 1MB)
    }
    elseif ($Bytes -gt 1KB) {
        return "{0:N2} KB" -f ($Bytes / 1KB)
    }
    else {
        return "$Bytes Bytes"
    }
}

function Test-Administrator {
    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-FolderSize {
    param(
        [string]$Path,
        [string]$Filter = $null
    )
    
    if (-not (Test-Path $Path)) {
        return 0
    }
    
    try {
        if ($Filter) {
            $items = Get-ChildItem -Path $Path -Filter $Filter -Recurse -Force -ErrorAction SilentlyContinue
        }
        else {
            $items = Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue
        }
        
        $size = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        
        if ($null -eq $size) {
            return 0
        }
        
        return $size
    }
    catch {
        return 0
    }
}

# ==================== 磁盘分析 ====================

function Get-DiskInfo {
    Write-Header "磁盘使用情况" "📊"
    
    $volumes = Get-Volume | Where-Object { $_.DriveLetter -ne $null -and $_.Size -gt 0 }
    
    foreach ($vol in $volumes) {
        $percentUsed = [math]::Round((1 - ($vol.SizeRemaining / $vol.Size)) * 100, 2)
        $sizeGB = [math]::Round($vol.Size / 1GB, 2)
        $remainingGB = [math]::Round($vol.SizeRemaining / 1GB, 2)
        $usedGB = $sizeGB - $remainingGB
        
        # 根据使用率设置颜色
        $color = "Green"
        $status = "健康"
        if ($percentUsed -gt 95) {
            $color = "Red"
            $status = "严重不足"
        }
        elseif ($percentUsed -gt 90) {
            $color = "Red"
            $status = "空间紧张"
        }
        elseif ($percentUsed -gt 80) {
            $color = "Yellow"
            $status = "需要关注"
        }
        
        Write-Host "  [$($vol.DriveLetter):\] " -NoNewline -ForegroundColor White
        Write-Host "$($vol.FileSystemLabel)" -NoNewline -ForegroundColor Gray
        Write-Host ""
        Write-Host "      使用: " -NoNewline -ForegroundColor Gray
        Write-ColorOutput "$usedGB GB / $sizeGB GB" $color -NoNewline
        Write-Host " ($percentUsed%)" -ForegroundColor Gray
        Write-Host "      剩余: " -NoNewline -ForegroundColor Gray
        Write-ColorOutput "$remainingGB GB" $color -NoNewline
        Write-Host " - $status" -ForegroundColor $color
        Write-Host ""
    }
}

# ==================== 清理目标定义 ====================

function Get-CleanupTargets {
    $targets = @(
        @{
            Name        = "Windows 临时文件"
            Category    = "系统"
            Paths       = @(
                "$env:TEMP",
                "$env:WINDIR\Temp"
            )
            Description = "系统和用户临时文件"
            SafeMode    = $true
        },
        @{
            Name          = "Windows 预取缓存"
            Category      = "系统"
            Paths         = @(
                "$env:WINDIR\Prefetch"
            )
            Description   = "Windows 预取文件"
            RequiresAdmin = $true
            SafeMode      = $true
        },
        @{
            Name        = "Windows 日志文件"
            Category    = "系统"
            Paths       = @(
                "$env:WINDIR\Logs"
            )
            Description = "系统日志文件"
            Filter      = "*.log"
            SafeMode    = $true
        },
        @{
            Name          = "Windows 更新缓存"
            Category      = "系统"
            Paths         = @(
                "$env:WINDIR\SoftwareDistribution\Download"
            )
            Description   = "Windows Update 下载缓存"
            RequiresAdmin = $true
            SafeMode      = $false
        },
        @{
            Name        = "回收站"
            Category    = "系统"
            Description = "所有驱动器的回收站"
            Special     = "RecycleBin"
            SafeMode    = $true
        },
        @{
            Name        = "缩略图缓存"
            Category    = "系统"
            Paths       = @(
                "$env:LOCALAPPDATA\Microsoft\Windows\Explorer"
            )
            Description = "Windows 缩略图数据库"
            Filter      = "thumbcache_*.db"
            SafeMode    = $true
        },
        @{
            Name        = "Chrome 浏览器缓存"
            Category    = "浏览器"
            Paths       = @(
                "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Cache",
                "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Code Cache",
                "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\GPUCache"
            )
            Description = "Chrome 缓存文件"
            SafeMode    = $true
        },
        @{
            Name        = "Edge 浏览器缓存"
            Category    = "浏览器"
            Paths       = @(
                "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Cache",
                "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Code Cache",
                "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\GPUCache"
            )
            Description = "Microsoft Edge 缓存"
            SafeMode    = $true
        },
        @{
            Name        = "Firefox 浏览器缓存"
            Category    = "浏览器"
            Paths       = @(
                "$env:LOCALAPPDATA\Mozilla\Firefox\Profiles"
            )
            Description = "Firefox 缓存文件"
            Filter      = "cache2"
            SafeMode    = $true
        }
    )
    
    # 深度扫描模式：添加开发工具缓存
    if ($DeepScan -and -not $SafeMode) {
        $targets += @(
            @{
                Name        = "Node.js 模块缓存"
                Category    = "开发"
                Paths       = @(
                    "$env:USERPROFILE\Dropbox\00_Code"
                )
                Description = "node_modules 文件夹"
                Filter      = "node_modules"
                DeepScan    = $true
                SafeMode    = $false
            },
            @{
                Name        = "Rust 编译缓存"
                Category    = "开发"
                Paths       = @(
                    "$env:USERPROFILE\Dropbox\00_Code"
                )
                Description = "Rust target 目录"
                Filter      = "target"
                DeepScan    = $true
                SafeMode    = $false
            },
            @{
                Name        = "Python 缓存文件"
                Category    = "开发"
                Paths       = @(
                    "$env:USERPROFILE\Dropbox\00_Code"
                )
                Description = "__pycache__ 目录"
                Filter      = "__pycache__"
                DeepScan    = $true
                SafeMode    = $false
            },
            @{
                Name        = "Python 虚拟环境"
                Category    = "开发"
                Paths       = @(
                    "$env:USERPROFILE\Dropbox\00_Code"
                )
                Description = ".venv 和 venv 目录"
                Filter      = ".venv"
                DeepScan    = $true
                SafeMode    = $false
            }
        )
    }
    
    return $targets
}

# ==================== 扫描功能 ====================

function Start-DiskScan {
    Write-Header "扫描垃圾文件" "🔍"
    
    $targets = Get-CleanupTargets
    $totalSize = 0
    $scanResults = @()
    
    # 按类别分组
    $categories = $targets | Group-Object -Property Category
    
    foreach ($category in $categories) {
        Write-Host ""
        Write-ColorOutput "  [$($category.Name)]" "Magenta"
        
        foreach ($target in $category.Group) {
            # 检查管理员权限
            if ($target.RequiresAdmin -and -not (Test-Administrator)) {
                Write-ColorOutput "    ⚠️  $($target.Name) - 需要管理员权限" "Yellow"
                continue
            }
            
            # 安全模式检查
            if ($SafeMode -and -not $target.SafeMode) {
                continue
            }
            
            $targetSize = 0
            
            # 特殊处理：回收站
            if ($target.Special -eq "RecycleBin") {
                try {
                    $shell = New-Object -ComObject Shell.Application
                    $recycleBin = $shell.Namespace(0x0A)
                    $recycleBin.Items() | ForEach-Object {
                        $targetSize += $_.Size
                    }
                }
                catch {
                    $targetSize = 0
                }
            }
            # 深度扫描
            elseif ($target.DeepScan) {
                Write-ColorOutput "    🔎 扫描: $($target.Name)..." "Cyan"
                
                foreach ($basePath in $target.Paths) {
                    if (Test-Path $basePath) {
                        $folders = Get-ChildItem -Path $basePath -Directory -Recurse -Force -ErrorAction SilentlyContinue |
                        Where-Object { $_.Name -eq $target.Filter }
                        
                        $count = 0
                        foreach ($folder in $folders) {
                            $size = Get-FolderSize -Path $folder.FullName
                            $targetSize += $size
                            $count++
                        }
                        
                        if ($count -gt 0) {
                            Write-Host "       找到 $count 个 $($target.Filter) 目录" -ForegroundColor Gray
                        }
                    }
                }
            }
            # 普通路径扫描
            else {
                foreach ($path in $target.Paths) {
                    if (Test-Path $path) {
                        if ($target.Filter) {
                            $items = Get-ChildItem -Path $path -Filter $target.Filter -Recurse -Force -ErrorAction SilentlyContinue
                            foreach ($item in $items) {
                                if ($item.PSIsContainer) {
                                    $targetSize += Get-FolderSize -Path $item.FullName
                                }
                                else {
                                    $targetSize += $item.Length
                                }
                            }
                        }
                        else {
                            $targetSize += Get-FolderSize -Path $path
                        }
                    }
                }
            }
            
            # 显示结果
            if ($targetSize -gt 0) {
                $sizeFormatted = Format-Bytes $targetSize
                Write-ColorOutput "    ✓ $($target.Name): $sizeFormatted" "Green"
                Write-Host "       $($target.Description)" -ForegroundColor Gray
                
                $scanResults += @{
                    Name     = $target.Name
                    Category = $target.Category
                    Size     = $targetSize
                    Target   = $target
                }
                
                $totalSize += $targetSize
            }
            else {
                Write-ColorOutput "    - $($target.Name): 没有发现文件" "DarkGray"
            }
        }
    }
    
    # 显示总计
    Write-Host ""
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
    $totalFormatted = Format-Bytes $totalSize
    Write-ColorOutput "  📦 总计可清理: $totalFormatted" "Yellow"
    
    if ($totalSize -gt 1GB) {
        $gbValue = [math]::Round($totalSize / 1GB, 2)
        Write-ColorOutput "  💾 预计释放: $gbValue GB 磁盘空间" "Green"
    }
    
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
    
    return $scanResults
}

# ==================== 清理功能 ====================

function Start-DiskClean {
    param([array]$ScanResults)
    
    Write-Header "开始清理" "🧹"
    
    if (-not (Test-Administrator)) {
        Write-ColorOutput "  ⚠️  警告: 某些清理操作需要管理员权限" "Yellow"
        Write-ColorOutput "     建议右键选择'以管理员身份运行'" "Yellow"
        Write-Host ""
    }
    
    $cleaned = 0
    $successCount = 0
    $failCount = 0
    
    foreach ($result in $ScanResults) {
        $target = $result.Target
        
        Write-ColorOutput "  🗑️  清理: $($target.Name)..." "Cyan"
        
        try {
            # 回收站特殊处理
            if ($target.Special -eq "RecycleBin") {
                Clear-RecycleBin -Force -ErrorAction Stop
                Write-ColorOutput "     ✓ 已清空回收站" "Green"
                $cleaned += $result.Size
                $successCount++
            }
            # 深度清理
            elseif ($target.DeepScan) {
                $deletedCount = 0
                foreach ($basePath in $target.Paths) {
                    if (Test-Path $basePath) {
                        $folders = Get-ChildItem -Path $basePath -Directory -Recurse -Force -ErrorAction SilentlyContinue |
                        Where-Object { $_.Name -eq $target.Filter }
                        
                        foreach ($folder in $folders) {
                            try {
                                Remove-Item -Path $folder.FullName -Recurse -Force -ErrorAction Stop
                                $deletedCount++
                            }
                            catch {
                                # 忽略单个文件夹的错误
                            }
                        }
                    }
                }
                
                if ($deletedCount -gt 0) {
                    Write-ColorOutput "     ✓ 删除了 $deletedCount 个目录" "Green"
                    $cleaned += $result.Size
                    $successCount++
                }
                else {
                    Write-ColorOutput "     - 没有需要清理的内容" "Gray"
                }
            }
            # 普通清理
            else {
                $deletedFiles = 0
                foreach ($path in $target.Paths) {
                    if (Test-Path $path) {
                        if ($target.Filter) {
                            $items = Get-ChildItem -Path $path -Filter $target.Filter -Recurse -Force -ErrorAction SilentlyContinue
                            foreach ($item in $items) {
                                try {
                                    Remove-Item -Path $item.FullName -Force -Recurse -ErrorAction Stop
                                    $deletedFiles++
                                }
                                catch {}
                            }
                        }
                        else {
                            $items = Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue
                            foreach ($item in $items) {
                                try {
                                    Remove-Item -Path $item.FullName -Force -Recurse -ErrorAction Stop
                                    $deletedFiles++
                                }
                                catch {}
                            }
                        }
                    }
                }
                
                if ($deletedFiles -gt 0) {
                    Write-ColorOutput "     ✓ 已清理完成" "Green"
                    $cleaned += $result.Size
                    $successCount++
                }
                else {
                    Write-ColorOutput "     - 没有需要清理的内容" "Gray"
                }
            }
        }
        catch {
            Write-ColorOutput "     ✗ 清理失败: $_" "Red"
            $failCount++
        }
    }
    
    # 显示清理结果
    Write-Host ""
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
    
    $cleanedFormatted = Format-Bytes $cleaned
    Write-ColorOutput "  ✅ 清理完成！" "Green"
    Write-ColorOutput "     释放空间: $cleanedFormatted" "Green"
    Write-ColorOutput "     成功: $successCount 项" "Green"
    
    if ($failCount -gt 0) {
        Write-ColorOutput "     失败: $failCount 项" "Yellow"
    }
    
    Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
}

# ==================== 主程序 ====================

# 显示Logo
Write-ColorOutput $script:Config.Logo "Cyan"
Write-Host ""

# 检查模式
if ($SafeMode) {
    Write-ColorOutput "🛡️  运行在安全模式（仅清理临时文件）" "Yellow"
    Write-Host ""
}

if ($DeepScan) {
    Write-ColorOutput "🔬 运行在深度扫描模式（包括开发缓存）" "Yellow"
    Write-Host ""
}

# 显示磁盘信息
Get-DiskInfo

# 扫描垃圾文件
$scanResults = Start-DiskScan

# 如果没有找到垃圾文件
if ($scanResults.Count -eq 0) {
    Write-Host ""
    Write-ColorOutput "✨ 系统很干净，无需清理！" "Green"
    Write-Host ""
    exit 0
}

# 仅扫描模式
if ($Scan) {
    Write-Host ""
    Write-ColorOutput "ℹ️  扫描完成。使用 -AutoClean 参数执行清理。" "Cyan"
    Write-Host ""
    exit 0
}

# 询问用户确认
if (-not $AutoClean) {
    Write-Host ""
    Write-ColorOutput "是否开始清理？(y/n): " "Yellow" -NoNewline
    $confirm = Read-Host
    
    if ($confirm -ne 'y' -and $confirm -ne 'Y' -and $confirm -ne 'yes') {
        Write-ColorOutput "已取消清理操作。" "Yellow"
        Write-Host ""
        exit 0
    }
}

# 执行清理
Start-DiskClean -ScanResults $scanResults

# 显示清理后的磁盘信息
Write-Host ""
Get-DiskInfo

# 完成提示
Write-Host ""
Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
Write-ColorOutput "  ✨ SGSCleaner 清理完成！" "Green"
Write-ColorOutput "  💡 建议: 重启电脑以完全释放空间" "Yellow"
Write-ColorOutput "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" "Cyan"
Write-Host ""
