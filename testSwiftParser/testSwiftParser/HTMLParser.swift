//
//  HTMLParser.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import Foundation

/// HTML解析器，将HTML字符串转换为HTMLNode树
class HTMLParser {
    /// 解析HTML字符串
    /// - Parameter htmlString: 要解析的HTML字符串
    /// - Returns: 解析后的根节点
    static func parse(_ htmlString: String) -> HTMLNode {
        let rootNode = HTMLNode(tagName: "root", attributes: [:])
        var currentNode = rootNode

        // 移除多余的空白字符，使解析更可靠
        var remainingString = htmlString.trimmingCharacters(in: .whitespacesAndNewlines)

        while !remainingString.isEmpty {
            // 查找开始标签
            if let startTagRange = remainingString.range(of: "<") {
                // 处理标签前的文本内容
                let beforeTag = remainingString[..<startTagRange.lowerBound]
                let beforeTagText = String(beforeTag).trimmingCharacters(
                    in: .whitespacesAndNewlines)
                if !beforeTagText.isEmpty {
                    // 如果当前节点是text类型，直接设置其文本内容
                    if currentNode.type == .text {
                        currentNode.textContent = beforeTagText
                    } else {
                        // 创建新的文本节点
                        let textNode = HTMLNode(
                            tagName: "text", attributes: [:], textContent: beforeTagText)
                        currentNode.addChild(textNode)
                    }
                }

                remainingString = String(remainingString[startTagRange.upperBound...])

                // 检查是开始标签还是结束标签
                if remainingString.hasPrefix("/") {
                    // 处理结束标签
                    remainingString = String(remainingString.dropFirst())
                    if let endTagRange = remainingString.range(of: ">"),
                        currentNode.parent != nil
                    {
                        // 提取标签名进行匹配
                        let tagName = remainingString[..<endTagRange.lowerBound].trimmingCharacters(
                            in: .whitespacesAndNewlines)
                        remainingString = String(remainingString[endTagRange.upperBound...])

                        // 找到对应的父节点（安全处理）
                        var tempNode = currentNode
                        // 向上查找匹配的标签或到达根节点
                        while tempNode.tagName.lowercased() != tagName.lowercased()
                            && tempNode.tagName.lowercased() != "root",
                            let tempParent = tempNode.parent
                        {
                            tempNode = tempParent
                        }

                        // 如果找到匹配的标签（不是根节点），则移动到其父节点
                        if tempNode.tagName.lowercased() == tagName.lowercased() {
                            if let tempParent = tempNode.parent {
                                currentNode = tempParent
                            }
                        }
                    }
                } else {
                    // 处理开始标签
                    let tagEndIndex =
                        remainingString.firstIndex(where: { ">/ ".contains($0) })
                        ?? remainingString.endIndex
                    let tagName = String(remainingString[..<tagEndIndex]).trimmingCharacters(
                        in: .whitespacesAndNewlines)
                    remainingString = String(remainingString[tagEndIndex...])

                    // 检查是否是自闭合标签
                    if remainingString.hasPrefix("/>") {
                        // 自闭合标签
                        remainingString = String(remainingString.dropFirst(2))
                        // 解析属性
                        var attributes: HTMLAttributes = [:]
                        // 创建节点但不改变当前节点
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                    } else {
                        // 解析属性
                        var attributes: HTMLAttributes = [:]
                        remainingString = parseAttributes(
                            from: remainingString, attributes: &attributes)

                        // 创建新节点
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                        currentNode = newNode
                    }
                }
            } else {
                // 剩余的都是文本内容
                let remainingText = remainingString.trimmingCharacters(in: .whitespacesAndNewlines)
                if !remainingText.isEmpty {
                    // 如果当前节点是text类型，直接设置其文本内容
                    if currentNode.type == .text {
                        currentNode.textContent = remainingText
                    } else {
                        // 创建新的文本节点
                        let textNode = HTMLNode(
                            tagName: "text", attributes: [:], textContent: remainingText)
                        currentNode.addChild(textNode)
                    }
                }
                remainingString = ""
            }
        }

        return rootNode
    }

    /// 解析HTML标签中的属性
    /// - Parameters:
    ///   - string: 包含属性的字符串
    ///   - attributes: 存储解析结果的属性字典
    /// - Returns: 解析完属性后的剩余字符串
    private static func parseAttributes(from string: String, attributes: inout HTMLAttributes)
        -> String
    {
        var remainingString = string.trimmingCharacters(in: .whitespacesAndNewlines)

        while !remainingString.isEmpty {
            // 检查是否到达标签结束
            if remainingString.hasPrefix(">") {
                return String(remainingString.dropFirst())
            }

            // 解析属性名
            let nameEndIndex =
                remainingString.firstIndex(where: { "= ".contains($0) }) ?? remainingString.endIndex
            let name = String(remainingString[..<nameEndIndex]).trimmingCharacters(
                in: .whitespacesAndNewlines)
            remainingString = String(remainingString[nameEndIndex...]).trimmingCharacters(
                in: .whitespacesAndNewlines)

            var value = ""

            // 检查是否有等号
            if remainingString.hasPrefix("=") {
                remainingString = String(remainingString.dropFirst()).trimmingCharacters(
                    in: .whitespacesAndNewlines)

                // 解析属性值（支持引号和无引号两种形式）
                if remainingString.hasPrefix("\"") {  // 双引号属性值
                    remainingString = String(remainingString.dropFirst())
                    if let valueEndIndex = remainingString.range(of: "\"")?.lowerBound {
                        value = String(remainingString[..<valueEndIndex])
                        remainingString = String(
                            remainingString[remainingString.index(after: valueEndIndex)...]
                        ).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                } else if remainingString.hasPrefix("'") {  // 单引号属性值
                    remainingString = String(remainingString.dropFirst())
                    if let valueEndIndex = remainingString.range(of: "'")?.lowerBound {
                        value = String(remainingString[..<valueEndIndex])
                        remainingString = String(
                            remainingString[remainingString.index(after: valueEndIndex)...]
                        ).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                } else {  // 无引号属性值
                    let valueEndIndex =
                        remainingString.firstIndex(where: { "> ".contains($0) })
                        ?? remainingString.endIndex
                    value = String(remainingString[..<valueEndIndex])
                    remainingString = String(remainingString[valueEndIndex...]).trimmingCharacters(
                        in: .whitespacesAndNewlines)
                }
            } else {
                // 没有等号的情况下，属性值为空
                value = ""
            }

            // 存储属性（键转为小写以确保一致性）
            if !name.isEmpty {
                attributes[name.lowercased()] = value
            }
        }

        return remainingString
    }
}
