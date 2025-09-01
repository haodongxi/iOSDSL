#!/usr/bin/env swift

import Foundation

// 复制HTMLNode和HTMLParser的核心代码进行测试
enum HTMLNodeType {
    case view, text, button, image, list, unknown
}

typealias HTMLAttributes = [String: String]

class HTMLNode {
    let type: HTMLNodeType
    let tagName: String
    let attributes: HTMLAttributes
    let textContent: String?
    var children: [HTMLNode] = []
    weak var parent: HTMLNode?
    
    init(tagName: String, attributes: HTMLAttributes = [:], textContent: String? = nil) {
        self.tagName = tagName
        self.attributes = attributes
        self.textContent = textContent
        
        switch tagName.lowercased() {
        case "view": self.type = .view
        case "text": self.type = .text
        case "button": self.type = .button
        case "image": self.type = .image
        case "list": self.type = .list
        default: self.type = .unknown
        }
    }
    
    func addChild(_ child: HTMLNode) {
        children.append(child)
        child.parent = self
    }
    
    func attribute(forKey key: String) -> String? {
        return attributes[key.lowercased()]
    }
}

class HTMLParser {
    static func parse(_ htmlString: String) -> HTMLNode {
        let rootNode = HTMLNode(tagName: "root", attributes: [:])
        var currentNode = rootNode
        var remainingString = htmlString.trimmingCharacters(in: .whitespacesAndNewlines)

        while !remainingString.isEmpty {
            if let startTagRange = remainingString.range(of: "<") {
                let beforeTag = remainingString[..<startTagRange.lowerBound]
                if !beforeTag.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    let textNode = HTMLNode(tagName: "text", attributes: [:], textContent: String(beforeTag))
                    currentNode.addChild(textNode)
                }

                remainingString = String(remainingString[startTagRange.upperBound...])

                if remainingString.hasPrefix("/") {
                    remainingString = String(remainingString.dropFirst())
                    if let endTagRange = remainingString.range(of: ">"),
                       currentNode.parent != nil {
                        let tagName = remainingString[..<endTagRange.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
                        remainingString = String(remainingString[endTagRange.upperBound...])
                        
                        var tempNode = currentNode
                        while tempNode.tagName.lowercased() != tagName.lowercased() && tempNode.tagName.lowercased() != "root",
                              let tempParent = tempNode.parent {
                            tempNode = tempParent
                        }
                        
                        if tempNode.tagName.lowercased() == tagName.lowercased() {
                            if let tempParent = tempNode.parent {
                                currentNode = tempParent
                            }
                        }
                    }
                } else {
                    let tagEndIndex = remainingString.firstIndex(where: { ">/ ".contains($0) }) ?? remainingString.endIndex
                    let tagName = String(remainingString[..<tagEndIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
                    remainingString = String(remainingString[tagEndIndex...])

                    if remainingString.hasPrefix("/>") {
                        remainingString = String(remainingString.dropFirst(2))
                        var attributes: HTMLAttributes = [:]
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                    } else {
                        var attributes: HTMLAttributes = [:]
                        remainingString = parseAttributes(from: remainingString, attributes: &attributes)
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                        currentNode = newNode
                    }
                }
            } else {
                if !remainingString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    let textNode = HTMLNode(tagName: "text", attributes: [:], textContent: remainingString)
                    currentNode.addChild(textNode)
                }
                remainingString = ""
            }
        }

        return rootNode
    }

    private static func parseAttributes(from string: String, attributes: inout HTMLAttributes) -> String {
        var remainingString = string.trimmingCharacters(in: .whitespacesAndNewlines)

        while !remainingString.isEmpty {
            if remainingString.hasPrefix(">") {
                return String(remainingString.dropFirst())
            }

            let nameEndIndex = remainingString.firstIndex(where: { "= ".contains($0) }) ?? remainingString.endIndex
            let name = String(remainingString[..<nameEndIndex]).trimmingCharacters(in: .whitespacesAndNewlines)
            remainingString = String(remainingString[nameEndIndex...]).trimmingCharacters(in: .whitespacesAndNewlines)

            var value = ""
            
            if remainingString.hasPrefix("=") {
                remainingString = String(remainingString.dropFirst()).trimmingCharacters(in: .whitespacesAndNewlines)
                
                if remainingString.hasPrefix("\"") {
                    remainingString = String(remainingString.dropFirst())
                    if let valueEndIndex = remainingString.range(of: "\"")?.lowerBound {
                        value = String(remainingString[..<valueEndIndex])
                        remainingString = String(remainingString[remainingString.index(after: valueEndIndex)...]).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                } else if remainingString.hasPrefix("'") {
                    remainingString = String(remainingString.dropFirst())
                    if let valueEndIndex = remainingString.range(of: "'")?.lowerBound {
                        value = String(remainingString[..<valueEndIndex])
                        remainingString = String(remainingString[remainingString.index(after: valueEndIndex)...]).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                } else {
                    let valueEndIndex = remainingString.firstIndex(where: { "> ".contains($0) }) ?? remainingString.endIndex
                    value = String(remainingString[..<valueEndIndex])
                    remainingString = String(remainingString[valueEndIndex...]).trimmingCharacters(in: .whitespacesAndNewlines)
                }
            } else {
                value = ""
            }

            if !name.isEmpty {
                attributes[name.lowercased()] = value
            }
        }

        return remainingString
    }
}

// 测试函数
func printNodeTree(_ node: HTMLNode, level: Int = 0) {
    let indent = String(repeating: "  ", count: level)
    let attributesStr = node.attributes.map { "\($0.key)=\($0.value)" }.joined(separator: ", ")
    print("\(indent)\(node.tagName) [\(attributesStr)]")
    if let text = node.textContent, !text.isEmpty {
        print("\(indent)  text: \(text)")
    }
    for child in node.children {
        printNodeTree(child, level: level + 1)
    }
}

// 测试HTML解析
let testHTML = """
<view background-color="F0F0F0" width="350" height="600">
    <list left="20" top="350" width="310" height="200" background-color="FFFFFF">
        <view background-color="F0F0F0" width="300" height="60">
            <text left="10" top="10" text-color="333333" font-size="16">第一个项目</text>
            <text left="10" top="35" text-color="666666" font-size="12">这是一个带样式的列表项</text>
        </view>
        <view background-color="E8F5E8" width="300" height="50">
            <text left="10" top="15" text-color="006600" font-size="14">绿色背景的项目</text>
        </view>
        <text text-color="0066CC" font-size="14">简单文本项目</text>
    </list>
</view>
"""

print("=== 测试HTML解析 ===")
let rootNode = HTMLParser.parse(testHTML)
print("解析完成，根节点子节点数量: \(rootNode.children.count)")
printNodeTree(rootNode)
print("=== 测试完成 ===")