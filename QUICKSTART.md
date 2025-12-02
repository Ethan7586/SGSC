# SGSCleaner 快速开始指南

## 🎯 5 分钟上手

### 步骤 1: 打开 PowerShell

```powershell
# 右键开始菜单 -> Windows PowerShell
# 或者按 Win + X -> PowerShell
```

### 步骤 2: 进入 SGSCleaner 目录

```powershell
cd "C:\Users\Ethan\Dropbox\00_Code\Nine Heavens\SGSCleaner"
```

### 步骤 3: 先扫描看看

```powershell
.\SGSCleaner.ps1 -Scan
```

### 步骤 4: 执行清理

```powershell
.\SGSCleaner.ps1 -AutoClean
```

---

## 💡 常用命令

```powershell
# 仅查看，不删除
.\SGSCleaner.ps1 -Scan

# 普通清理（临时文件 + 浏览器缓存）
.\SGSCleaner.ps1 -AutoClean

# 深度清理（包括开发缓存）
.\SGSCleaner.ps1 -DeepScan -AutoClean

# 安全模式（仅临时文件）
.\SGSCleaner.ps1 -SafeMode -AutoClean
```

---

## ⚡ 一键清理

创建桌面快捷方式：

1. 右键桌面 -> 新建 -> 快捷方式
2. 位置输入：
   ```
   powershell.exe -ExecutionPolicy Bypass -File "C:\Users\Ethan\Dropbox\00_Code\Nine Heavens\SGSCleaner\SGSCleaner.ps1" -AutoClean
   ```
3. 命名为："SGSCleaner 清理工具"
4. 右键快捷方式 -> 属性 -> 高级 -> 勾选"用管理员身份运行"

双击即可一键清理！

---

**详细文档**: 查看 [README.md](./README.md)
