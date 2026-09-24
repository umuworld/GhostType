# 👻 GhostType

**模拟真人键盘输入，绕过网页粘贴限制**

一些在线平台（如学习通、考试系统等）会禁止粘贴操作。GhostType 通过 macOS 底层 API 模拟真实键盘输入，让每个字符看起来都是手动打出来的。

## 原理

```
普通粘贴:  Cmd+V → 浏览器 paste 事件 → 被 JavaScript 拦截 ❌

GhostType: CGEvent → 系统键盘事件 → 浏览器 keydown/input 事件 ✅
           ↑ 和真实键盘按键完全一样，网页无法区分
```

GhostType 使用 macOS 的 `CGEvent` API，通过 `CGEventKeyboardSetUnicodeString` 在操作系统 HID（硬件输入设备）层直接注入键盘事件。对于浏览器来说，这和你真的在一个字一个字地打完全没有区别。

## 安装

```bash
# 克隆仓库
git clone https://github.com/YOUR_USERNAME/GhostType.git
cd GhostType

# 一键安装
chmod +x install.sh
./install.sh
```

或者手动编译：

```bash
swiftc -O ghost_type.swift -o ghost_type
sudo cp ghost_type /usr/local/bin/
```

## 首次使用：授权辅助功能

GhostType 需要"辅助功能"权限才能模拟键盘输入：

1. 打开 **系统设置 → 隐私与安全性 → 辅助功能**
2. 点击 **+**，添加 **终端（Terminal）** 或你使用的终端应用
3. 确保开关已打开

## 使用方法

### 直接输入文本

```bash
ghost_type "你好，世界！Hello World!"
```

### 从文件读取

```bash
ghost_type -f answer.txt
```

### 从剪贴板读取

```bash
# 先复制内容，然后：
ghost_type -c
```

### 从管道读取

```bash
echo "要输入的内容" | ghost_type
cat essay.txt | ghost_type
```

### 调整打字速度

```bash
# 每个字符间隔 30ms（更慢，更像真人）
ghost_type -d 30 "慢慢打字"

# 每个字符间隔 5ms（快速）
ghost_type -d 5 -f answer.txt
```

### 调整倒计时

```bash
# 倒计时 10 秒（给你更多时间点击输入框）
ghost_type -w 10 "需要更多准备时间"

# 倒计时 3 秒
ghost_type -w 3 -c
```

## 完整参数

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `<文本>` | 直接指定要输入的文本 | - |
| `-f, --file <路径>` | 从文件读取内容 | - |
| `-c, --clipboard` | 从剪贴板读取内容 | - |
| `-d, --delay <毫秒>` | 字符间隔时间 | 15ms |
| `-w, --wait <秒>` | 倒计时秒数 | 5秒 |
| `-h, --help` | 显示帮助信息 | - |

## 使用场景

- ✅ 学习通等平台禁止粘贴时，自动输入答案
- ✅ 任何禁止粘贴的网页输入框
- ✅ 需要模拟真人输入速度的自动化场景

## 技术细节

核心代码只做三件事：

1. **创建虚拟键盘事件** — `CGEvent(keyboardEventSource:virtualKey:keyDown:)`
2. **注入 Unicode 字符** — `CGEventKeyboardSetUnicodeString()` 将任意 Unicode 字符（包括中文、emoji）绑定到键盘事件
3. **投递到系统事件流** — `CGEvent.post(tap: .cghidEventTap)` 在 HID 层注入，与物理键盘事件无差别

## 系统要求

- macOS 10.15 (Catalina) 或更高版本
- Swift 5.0+
- 辅助功能权限

## 免责声明

本工具仅供学习和研究使用。请合理使用，遵守相关平台的使用规范。

## License

MIT License
