#!/usr/bin/env swift

// GhostType - 模拟真人键盘输入，绕过网页粘贴限制
// https://github.com/user/GhostType
//
// 原理：使用 macOS CGEvent API 在系统底层注入键盘事件，
// 每个字符都通过 CGEventKeyboardSetUnicodeString 直接发送 Unicode，
// 对网页来说和真人打字完全一样。

import Foundation
import CoreGraphics

// MARK: - 配置

struct Config {
    var text: String = ""
    var delayMs: UInt32 = 15        // 每个字符间隔（毫秒）
    var countdownSec: Int = 5       // 倒计时秒数
    var inputMode: InputMode = .text
    
    enum InputMode {
        case text       // 直接输入文本
        case file       // 从文件读取
        case clipboard  // 从剪贴板读取
        case stdin      // 从标准输入读取
    }
}

// MARK: - 核心打字引擎

class GhostTyper {
    let config: Config
    
    init(config: Config) {
        self.config = config
    }
    
    /// 发送单个 Unicode 字符
    func typeChar(_ char: Character) {
        let str = String(char)
        let utf16 = Array(str.utf16)
        
        // 按下
        if let keyDown = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true) {
            keyDown.keyboardSetUnicodeString(stringLength: utf16.count, unicodeString: utf16)
            keyDown.post(tap: .cghidEventTap)
        }
        
        // 松开
        if let keyUp = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: false) {
            keyUp.keyboardSetUnicodeString(stringLength: utf16.count, unicodeString: utf16)
            keyUp.post(tap: .cghidEventTap)
        }
        
        usleep(config.delayMs * 1000)
    }
    
    /// 模拟按下 Return 键
    func pressReturn() {
        if let keyDown = CGEvent(keyboardEventSource: nil, virtualKey: 36, keyDown: true) {
            keyDown.post(tap: .cghidEventTap)
        }
        if let keyUp = CGEvent(keyboardEventSource: nil, virtualKey: 36, keyDown: false) {
            keyUp.post(tap: .cghidEventTap)
        }
        usleep(30000)
    }
    
    /// 模拟按下 Tab 键
    func pressTab() {
        if let keyDown = CGEvent(keyboardEventSource: nil, virtualKey: 48, keyDown: true) {
            keyDown.post(tap: .cghidEventTap)
        }
        if let keyUp = CGEvent(keyboardEventSource: nil, virtualKey: 48, keyDown: false) {
            keyUp.post(tap: .cghidEventTap)
        }
        usleep(30000)
    }
    
    /// 打字主函数
    func typeString(_ text: String) {
        let total = text.count
        var typed = 0
        
        for char in text {
            if char == "\n" {
                pressReturn()
            } else if char == "\t" {
                pressTab()
            } else {
                typeChar(char)
            }
            typed += 1
            
            // 每100个字符报告一次进度
            if typed % 100 == 0 {
                let percent = Int(Double(typed) / Double(total) * 100)
                print("\r⌨️  进度: \(typed)/\(total) (\(percent)%)", terminator: "")
                fflush(stdout)
            }
        }
        print("\r⌨️  进度: \(total)/\(total) (100%)")
    }
    
    /// 倒计时
    func countdown() {
        print("⏳ 你有 \(config.countdownSec) 秒时间，请点击目标输入框...")
        for i in stride(from: config.countdownSec, through: 1, by: -1) {
            print("  \(i)...")
            sleep(1)
        }
        print("✍️  开始打字...\n")
    }
    
    /// 运行
    func run() {
        countdown()
        typeString(config.text)
        print("\n✅ 打字完成！共输入 \(config.text.count) 个字符")
    }
}

// MARK: - 剪贴板读取

func getClipboardContent() -> String? {
    let pipe = Pipe()
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/pbpaste")
    process.standardOutput = pipe
    
    do {
        try process.run()
        process.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)
    } catch {
        return nil
    }
}

// MARK: - 标准输入读取

func readStdin() -> String {
    var lines: [String] = []
    while let line = readLine(strippingNewline: false) {
        lines.append(line)
    }
    return lines.joined()
}

// MARK: - 帮助信息

func printUsage() {
    let usage = """
    
    👻 GhostType - 模拟真人键盘输入，绕过网页粘贴限制
    
    用法:
      ghost_type <文本>                直接输入指定文本
      ghost_type -f <文件路径>          从文件读取内容并输入
      ghost_type -c                    从剪贴板读取内容并输入
      echo "文本" | ghost_type         从管道读取内容并输入
    
    选项:
      -d, --delay <毫秒>     每个字符之间的间隔，默认 15ms
      -w, --wait <秒>        倒计时秒数，默认 5 秒
      -h, --help             显示帮助信息
    
    示例:
      ghost_type "Hello, 你好世界！"
      ghost_type -f answer.txt
      ghost_type -c -d 20 -w 3
      cat essay.txt | ghost_type -d 10
    
    原理:
      使用 macOS CGEvent API 在操作系统底层模拟键盘输入。
      每个字符通过 CGEventKeyboardSetUnicodeString 直接注入，
      浏览器只能看到普通的 keydown/input 事件，和真人打字完全一样。
    
    注意:
      首次使用需要在 系统设置 → 隐私与安全性 → 辅助功能 中
      授权 osascript 或终端应用。
    
    """
    print(usage)
}

// MARK: - 参数解析

func parseArgs() -> Config? {
    var config = Config()
    let args = Array(CommandLine.arguments.dropFirst()) // 去掉程序名
    
    // 检查是否有管道输入
    let isPiped = isatty(fileno(stdin)) == 0
    
    if args.isEmpty && !isPiped {
        printUsage()
        return nil
    }
    
    var i = 0
    while i < args.count {
        switch args[i] {
        case "-h", "--help":
            printUsage()
            return nil
            
        case "-f", "--file":
            i += 1
            guard i < args.count else {
                print("❌ -f 后面需要指定文件路径")
                return nil
            }
            config.inputMode = .file
            let path = (args[i] as NSString).expandingTildeInPath
            guard let content = try? String(contentsOfFile: path, encoding: .utf8) else {
                print("❌ 无法读取文件: \(args[i])")
                return nil
            }
            config.text = content
            
        case "-c", "--clipboard":
            config.inputMode = .clipboard
            guard let content = getClipboardContent(), !content.isEmpty else {
                print("❌ 剪贴板为空")
                return nil
            }
            config.text = content
            
        case "-d", "--delay":
            i += 1
            guard i < args.count, let delay = UInt32(args[i]) else {
                print("❌ -d 后面需要指定毫秒数")
                return nil
            }
            config.delayMs = delay
            
        case "-w", "--wait":
            i += 1
            guard i < args.count, let wait = Int(args[i]) else {
                print("❌ -w 后面需要指定秒数")
                return nil
            }
            config.countdownSec = wait
            
        default:
            if args[i].hasPrefix("-") {
                print("❌ 未知选项: \(args[i])")
                printUsage()
                return nil
            }
            // 当作直接输入的文本
            config.inputMode = .text
            config.text = args[i]
        }
        i += 1
    }
    
    // 如果是管道输入且还没有文本
    if isPiped && config.text.isEmpty {
        config.inputMode = .stdin
        config.text = readStdin()
    }
    
    if config.text.isEmpty {
        print("❌ 没有输入内容")
        return nil
    }
    
    return config
}

// MARK: - 主程序

guard let config = parseArgs() else {
    exit(1)
}

print("👻 GhostType")
print("📝 待输入: \(config.text.prefix(50))\(config.text.count > 50 ? "..." : "")")
print("⚡ 速度: 每字符 \(config.delayMs)ms")
print("")

let typer = GhostTyper(config: config)
typer.run()
