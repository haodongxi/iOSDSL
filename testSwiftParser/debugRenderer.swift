import Foundation

// 创建一个详细的测试程序来调试解析和渲染问题
@main
struct DebugRenderer {
    static func main() {
        // 示例HTML代码 - 与ViewController中相同的内容
        let htmlString = """
        <view background-color="F0F0F0" width="375" height="812">
                <view left="50" top="50" background-color="FF0000" width="50" height="50">
                </view>
        </view>
        """
        
        print("=== HTML字符串内容 ===")
        print(htmlString)
        
        // 解析HTML
        print("\n=== 开始解析HTML ===")
        let rootNode = HTMLParser.parse(htmlString)
        
        // 打印解析结果的详细信息
        print("\n=== 解析结果详细信息 ===")
        printNodeDetails(node: rootNode, indent: 0)
        
        // 检查最外层节点
        if let firstChild = rootNode.children.first {
            print("\n=== 最外层节点信息 ===")
            print("标签名: \(firstChild.tagName)")
            print("属性数量: \(firstChild.attributes.count)")
            print("所有属性: \(firstChild.attributes)")
            
            // 检查子节点
            if let subViewNode = firstChild.children.first {
                print("\n=== 子视图节点信息 ===")
                print("标签名: \(subViewNode.tagName)")
                print("属性数量: \(subViewNode.attributes.count)")
                print("所有属性: \(subViewNode.attributes)")
                
                // 检查特定属性是否存在
                print("\n=== 子视图关键属性检查 ===")
                print("left属性: \(subViewNode.attribute(forKey: "left") ?? "不存在")")
                print("top属性: \(subViewNode.attribute(forKey: "top") ?? "不存在")")
                print("background-color属性: \(subViewNode.attribute(forKey: "background-color") ?? "不存在")")
                print("width属性: \(subViewNode.attribute(forKey: "width") ?? "不存在")")
                print("height属性: \(subViewNode.attribute(forKey: "height") ?? "不存在")")
            }
        }
        
        print("\n=== 调试完成 ===")
        print("根据上述信息，可以确定：")
        print("1. 解析器是否正确解析了所有属性")
        print("2. 属性的键值对是否完整")
        print("3. 节点层级关系是否正确")
    }
    
    // 递归打印节点详情
    private static func printNodeDetails(node: HTMLNode, indent: Int) {
        let indentStr = String(repeating: "  ", count: indent)
        
        // 打印节点基本信息
        if node.tagName == "text" {
            if let textContent = node.textContent, !textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                print("\(indentStr)文本节点: '\(textContent)'\n\(indentStr) 属性: \(node.attributes)")
            }
        } else {
            print("\(indentStr)元素节点: \(node.tagName)")
            print("\(indentStr) 属性: \(node.attributes)")
            print("\(indentStr) 子节点数量: \(node.children.count)")
        }
        
        // 递归打印子节点
        for child in node.children {
            printNodeDetails(node: child, indent: indent + 1)
        }
    }
}