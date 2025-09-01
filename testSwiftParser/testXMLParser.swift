import Foundation

// 测试XML格式视图结构的解析
@main
struct TestXMLParser {
    static func main() {
        let xmlViewString = """
<view background-color="F0F0F0" width="375" height="812"> 
         <view left="50" top="50" background-color="FF0000" width="50" height="50"> 
         </view> 
 </view>
"""

    print("=== 解析XML格式视图结构 ===")
    let rootNode = HTMLParser.parse(xmlViewString)

    print("\n=== 解析结果 ===")
    printNode(node: rootNode, indent: 0)

    print("\n=== 详细属性信息 ===")
    func printNodeDetails(_ node: HTMLNode, level: Int = 0) {
        let indent = String(repeating: "  ", count: level)
        print("\(indent)标签: \(node.tagName)")
        
        if !node.attributes.isEmpty {
            print("\(indent)属性: \(node.attributes)")
        }
        
        if let textContent = node.textContent, !textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            print("\(indent)文本: '\(textContent)'")
        }
        
        for child in node.children {
            printNodeDetails(child, level: level + 1)
        }
    }

        printNodeDetails(rootNode)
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