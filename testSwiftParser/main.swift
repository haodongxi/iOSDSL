import Foundation

class TestHTMLParser {
    static func test() {
        // 读取简单测试HTML文件
        let simpleHTML = try! String(contentsOfFile: "/Users/haodongsheng/Documents/test/testSwiftParser/simple_test.html", encoding: .utf8)
        
        print("=== 简单测试HTML内容 ===")
        print(simpleHTML)
        print("\n=== 解析结果 ===")
        
        // 解析HTML
        let rootNode = HTMLParser.parse(simpleHTML)
        
        // 打印解析结果
        printNode(node: rootNode, indent: 0)
        
        print("\n=== 详细测试HTML内容 ===")
        let testHTML = try! String(contentsOfFile: "/Users/haodongsheng/Documents/test/testSwiftParser/testHTMLParser.html", encoding: .utf8)
        print(testHTML)
        print("\n=== 解析结果 ===")
        
        // 解析详细HTML
        let detailedRootNode = HTMLParser.parse(testHTML)
        
        // 打印解析结果
        printNode(node: detailedRootNode, indent: 0)
    }
    
    private static func printNode(node: HTMLNode, indent: Int) {
        let indentStr = String(repeating: "  ", count: indent)
        
        if node.tagName == "text" {
            if let textContent = node.textContent, !textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                print("\(indentStr)文本: '\(textContent)'")
            }
        } else {
            print("\(indentStr)标签: \(node.tagName)")
            if !node.attributes.isEmpty {
                print("\(indentStr)属性: \(node.attributes)")
            }
        }
        
        for child in node.children {
            printNode(node: child, indent: indent + 1)
        }
    }
}

// 运行测试
TestHTMLParser.test()