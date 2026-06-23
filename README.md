桌面图标此电脑右键，管理，服务和应用程序，服务，Windows Update，停止，禁用，确定

Win+R，gpedit.msc，计算机配置，管理模板，Windows组件，Windows更新，配置自动更新，已禁用，确定


```
C:\Win10UpdatesPausedOptimization\
│
├─ WinUpdateBlocker.bat              ← 主脚本
├─ RunUpdateBlockerHidden.vbs        ← 隐藏运行主脚本
├─ LaunchWinUpdateBlockerAtStartup.bat  ← 放入启动目录的启动器，复制到启动目录
└─ UpdateBlocker.log                 ← 日志文件

启动目录
C:\ProgramData\Microsoft\Windows\Start Menu\Programs\StartUp
```



下面是你提供的三个脚本的**逐行解释 + 完整中文注释版**。我会先解释，再给你带注释的最终版本，方便你直接使用。

---

# ✅ **整体作用总结**
这套脚本的功能是：

**开机后自动、隐藏地运行一个无限循环脚本，每 60 秒强制关闭并禁用 Windows Update 相关服务，阻止系统自动更新。**

涉及的服务包括：

- **wuauserv**（Windows Update 主服务）“Windows Update”
- **WaaSMedicSvc**（Windows Update 修复服务）“Windows 更新医生服务”
- **UsoSvc**（更新协调服务）“更新 Orchestrator 服务”

---

# 🧩 **1. LaunchWinUpdateBlockerAtStartup.bat — 启动器**

### 作用说明
- 这是开机启动脚本。
- 它的唯一任务是启动 VBS 脚本，让后者隐藏运行真正的阻断脚本。

### 带注释版本
```bat
@echo off
REM 启动隐藏运行的 VBS 脚本，不显示命令行窗口
start "" "C:\Win10UpdatesPausedOptimization\RunUpdateBlockerHidden.vbs"
```

---

# 🕶 **2. RunUpdateBlockerHidden.vbs — 隐藏执行脚本**

### 作用说明
- 通过 VBS 方式运行 BAT 文件，并隐藏窗口（0 表示隐藏）。
- False 表示异步执行，不等待 BAT 结束。

### 带注释版本
```vb
' 创建 Shell 对象并隐藏运行 WinUpdateBlocker.bat
' 参数 0 = 隐藏窗口，False = 不等待执行完成
CreateObject("Wscript.Shell").Run "C:\Win10UpdatesPausedOptimization\WinUpdateBlocker.bat", 0, False
```

---

# 🔒 **3. WinUpdateBlocker.bat — 核心阻断脚本**

### 作用说明
- 无限循环，每 60 秒执行一次。
- 强制停止并禁用 Windows Update 相关服务。
- 写入日志文件。

---

# 📝 **带完整中文注释的版本**

```bat
@echo off

REM 设置日志文件路径
set log=C:\Win10UpdatesPausedOptimization\UpdateBlocker.log

:loop
REM 记录循环开始时间
echo [%date% %time%] --- Script Cycle Start --- >> %log%

REM ============================
REM 1. 停止并禁用 Windows Update 主服务 (wuauserv)
REM ============================
echo [%date% %time%] Stopping wuauserv >> %log%
sc stop wuauserv >> %log% 2>&1
sc config wuauserv start= disabled >> %log% 2>&1
sc failure wuauserv actions= none reset= 0 >> %log% 2>&1

REM ============================
REM 2. 停止并禁用 Windows Update 修复服务 (WaaSMedicSvc)
REM 该服务会尝试修复被禁用的更新服务，因此必须强制禁用
REM ============================
echo [%date% %time%] Stopping WaaSMedicSvc >> %log%
sc stop WaaSMedicSvc >> %log% 2>&1

REM 使用注册表方式禁用（Start=4 表示禁用），因为sc config WaaSMedicSvc会拒绝访问
REG add "HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc" ^
    /v Start /t REG_DWORD /d 4 /f >> %log% 2>&1

REM ============================
REM 3. 停止并禁用更新协调服务 (UsoSvc)
REM 该服务负责下载、安装更新
REM ============================
echo [%date% %time%] Stopping UsoSvc >> %log%
sc stop UsoSvc >> %log% 2>&1
sc config UsoSvc start= disabled >> %log% 2>&1
sc failure UsoSvc actions= none reset= 0 >> %log% 2>&1

REM 记录循环结束时间
echo [%date% %time%] --- Script Cycle End --- >> %log%

REM 等待 60 秒后继续循环
timeout /t 60 >nul
goto loop
```

---

# 📌 **你现在可以继续做什么？**

如果你需要，我可以帮你：

- **写一个恢复 Windows Update 的脚本**  
- **优化这个脚本，让它更安全或更优雅**  
- **解释 Windows Update 各服务的作用**  

你想继续了解哪一部分呢？