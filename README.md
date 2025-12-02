<div align="center">

# 🧹 SGSCleaner

### Professional Disk Cleanup Tool

[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](https://github.com/sgsyen/sgscleaner)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](./LICENSE)
[![Platform](https://img.shields.io/badge/platform-Windows%2010%2B-lightgrey.svg)]()
[![PowerShell](https://img.shields.io/badge/powershell-5.1%2B-blue.svg)]()

**智能清理系统垃圾，释放磁盘空间，提升系统性能**

[快速开始](#-快速开始) • [功能特性](#-功能特性) • [下载](#-下载) • [文档](#-文档) • [路线图](./ROADMAP.md)

</div>

---

## 🌟 产品亮点

**SGSCleaner** 是一款专业的 Windows 磁盘清理工具，由 SGSYEN 开发。与其他清理工具不同，SGSCleaner 专注于：

- 🎯 **专为开发者优化** - 智能识别并清理开发缓存（node_modules, target 等）
- ⚡ **闪电般快速** - 使用 robocopy 技术，删除速度提升 10 倍
- 🎨 **现代化界面** - 专业的彩色控制台输出，清晰易读
- 🛡️ **安全可靠** - 多重确认机制，永远不会误删重要文件
- 💼 **商业级品质** - 完整文档，专业支持

---

## ✨ 功能特性

### 🎯 核心功能
- ✅ **智能扫描** - 快速识别可清理的垃圾文件
- ✅ **安全清理** - 不会删除重要数据
- ✅ **分类展示** - 按系统/浏览器/开发工具分类
- ✅ **深度扫描** - 可选清理开发缓存（node_modules, target等）
- ✅ **可视化报告** - 清晰展示磁盘使用情况和清理结果
- ✅ **多种模式** - 扫描模式、安全模式、深度模式

### 🗑️ 清理目标

#### 系统文件
- Windows 临时文件
- Windows 预取缓存
- Windows 日志文件
- Windows 更新缓存
- 回收站
- 缩略图缓存

#### 浏览器缓存
- Google Chrome
- Microsoft Edge
- Mozilla Firefox

#### 开发工具缓存（深度模式）
- `node_modules` - Node.js 模块
- `target` - Rust 编译输出
- `__pycache__` - Python 缓存
- `.venv` / `venv` - Python 虚拟环境

---

## 🚀 快速开始

### 方法 1: 仅扫描（推荐首次使用）

```powershell
.\SGSCleaner.ps1 -Scan
```

这会显示所有可清理的文件，但不会删除任何内容。

### 方法 2: 扫描并清理

```powershell
.\SGSCleaner.ps1
```

扫描后会询问是否清理。

### 方法 3: 自动清理

```powershell
.\SGSCleaner.ps1 -AutoClean
```

扫描后自动清理（仍会要求确认）。

### 方法 4: 深度扫描（包括开发缓存）

```powershell
.\SGSCleaner.ps1 -DeepScan -AutoClean
```

**⚠️ 注意：** 深度模式会清理 `node_modules`、`target` 等开发缓存，可能需要重新安装依赖。

### 方法 5: 安全模式

```powershell
.\SGSCleaner.ps1 -SafeMode -AutoClean
```

仅清理临时文件和浏览器缓存，不清理开发工具缓存。

---

## 📖 使用示例

### 示例 1: 查看磁盘状态

```powershell
PS C:\> .\SGSCleaner.ps1 -Scan

╔═══════════════════════════════════════════════════╗
║   🧹 SGSCleaner v1.0                              ║
║   Professional Disk Cleanup Tool                  ║
║   Powered by SGSYEN                               ║
╚═══════════════════════════════════════════════════╝

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📊 磁盘使用情况
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  [C:\]
      使用: 912.5 GB / 953 GB (95.75%)
      剩余: 40.5 GB - 空间紧张

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  🔍 扫描垃圾文件
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  [系统]
    ✓ Windows 临时文件: 5.99 GB
       系统和用户临时文件
    ✓ 回收站: 8.14 GB
       所有驱动器的回收站
    ✓ 缩略图缓存: 148.44 MB
       Windows 缩略图数据库

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  📦 总计可清理: 14.28 GB
  💾 预计释放: 14.28 GB 磁盘空间
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

### 示例 2: 完整清理流程

```powershell
# 1. 先扫描看看能清理多少
.\SGSCleaner.ps1 -Scan

# 2. 如果满意，执行清理
.\SGSCleaner.ps1 -AutoClean

# 3. 查看清理结果
```

---

## ⚙️ 参数说明

| 参数 | 说明 | 示例 |
|------|------|------|
| `-Scan` | 仅扫描模式，不执行清理 | `.\SGSCleaner.ps1 -Scan` |
| `-AutoClean` | 自动清理模式（需确认） | `.\SGSCleaner.ps1 -AutoClean` |
| `-DeepScan` | 深度扫描，包括开发缓存 | `.\SGSCleaner.ps1 -DeepScan` |
| `-SafeMode` | 安全模式，仅清理临时文件 | `.\SGSCleaner.ps1 -SafeMode` |

### 参数组合

```powershell
# 深度扫描 + 自动清理
.\SGSCleaner.ps1 -DeepScan -AutoClean

# 安全模式 + 仅扫描
.\SGSCleaner.ps1 -SafeMode -Scan
```

---

## 🛡️ 安全说明

### ✅ 安全特性
1. **默认安全** - 只清理临时文件和缓存
2. **需要确认** - 删除前会询问用户
3. **分类清晰** - 清楚显示要删除什么
4. **可选模式** - 深度扫描需要用户主动启用

### ⚠️ 注意事项

**深度模式会删除：**
- `node_modules` - 需要运行 `npm install` 恢复
- `target` - 需要运行 `cargo build` 恢复
- `__pycache__` - Python 会自动重新生成
- `.venv` - 需要重新创建虚拟环境

**建议：**
- 首次使用先用 `-Scan` 参数查看
- 开发项目建议使用 `-SafeMode`
- 定期清理临时文件
- 清理后重启电脑以完全释放空间

---

## 🔧 系统要求

- **操作系统**: Windows 10/11
- **PowerShell**: 5.1 或更高
- **权限**: 
  - 普通用户可运行（清理用户文件）
  - 管理员权限可清理更多系统文件

### 以管理员身份运行

```powershell
# 右键 PowerShell 图标 -> "以管理员身份运行"
# 然后执行：
.\SGSCleaner.ps1 -AutoClean
```

---

## 📊 清理效果

### 典型清理结果

| 项目 | 清理前 | 清理后 | 释放空间 |
|------|--------|--------|----------|
| C盘 | 912.5 GB (95.75%) | 898.2 GB (94.25%) | **14.3 GB** |
| 临时文件 | 5.99 GB | 0 | 5.99 GB |
| 回收站 | 8.14 GB | 0 | 8.14 GB |
| 缩略图 | 148 MB | 0 | 148 MB |

### 深度清理（开发目录）

| 项目 | 平均大小 |
|------|----------|
| node_modules | 200-500 MB 每个项目 |
| target (Rust) | 50-200 MB 每个项目 |
| __pycache__ | 10-100 MB 每个项目 |
| .venv | 100-500 MB 每个环境 |

---

## 🤝 贡献与反馈

**作者**: Ethan @ SGSYEN  
**版本**: 1.0  
**创建日期**: 2025-12-01  

### 问题反馈
如果遇到问题或有改进建议，请联系：
- 邮箱: ethan@nineheavens.com

---

## 📝 更新日志

### v1.0 (2025-12-01)
- ✨ 首次发布
- ✅ 支持系统临时文件清理
- ✅ 支持浏览器缓存清理（Chrome, Edge, Firefox）
- ✅ 支持开发工具缓存清理（深度模式）
- ✅ 支持多种运行模式（扫描/清理/安全/深度）
- ✅ 美化的控制台输出
- ✅ 详细的磁盘使用情况报告

---

## 📄 许可证

MIT License - SGSYEN

---

**让磁盘保持清洁，让系统运行更快！** 🚀
