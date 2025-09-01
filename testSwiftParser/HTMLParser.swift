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
        var index = htmlString.startIndex
        
        while index < htmlString.endIndex {
            // 查找标签开始
            if htmlString[index] == "<" {
                index = htmlString.index(after: index)
                
                // 检查是否是结束标签
                let isEndTag = index < htmlString.endIndex && htmlString[index] == "/"
                if isEndTag {
                    index = htmlString.index(after: index)
                }
                
                // 查找标签结束位置
                let tagEnd = findTagEnd(in: htmlString, from: index)
                let tagContent = String(htmlString[index..<tagEnd])
                
                if isEndTag {
                    // 处理结束标签
                    let tagName = tagContent.trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    // 向上查找匹配的标签
                    var tempNode = currentNode
                    while tempNode.parent != nil && tempNode.tagName.lowercased() != tagName.lowercased() {
                        if let parent = tempNode.parent {
                            tempNode = parent
                        }
                    }
                    
                    // 如果找到匹配的标签，则移动到其父节点
                    if tempNode.tagName.lowercased() == tagName.lowercased() {
                        if let parent = tempNode.parent {
                            currentNode = parent
                        }
                    }
                } else {
                    // 解析开始标签或自闭合标签
                    // 分离标签名和属性
                    let components = tagContent.split(separator: " ", maxSplits: 1)
                    let tagName = String(components[0]).trimmingCharacters(in: .whitespacesAndNewlines)
                    
                    var attributes: HTMLAttributes = [:]
                    if components.count > 1 {
                        let attributesString = String(components[1])
                        _ = parseAttributes(from: attributesString, attributes: &attributes)
                    }
                    
                    // 检查是否是自闭合标签
                    let isSelfClosing = tagContent.hasSuffix("/") || ["meta", "img", "br", "input"].contains(tagName.lowercased())
                    
                    if isSelfClosing {
                        // 创建自闭合标签节点
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                    } else {
                        // 创建开始标签节点
                        let newNode = HTMLNode(tagName: tagName, attributes: attributes)
                        currentNode.addChild(newNode)
                        currentNode = newNode
                    }
                }
                
                // 移动到标签结束位置
                if tagEnd < htmlString.endIndex && htmlString[tagEnd] == ">" {
                    index = htmlString.index(after: tagEnd)
                } else {
                    index = tagEnd
                }
            } else {
                // 处理文本内容
                let textStart = index
                while index < htmlString.endIndex && htmlString[index] != "<" {
                    index = htmlString.index(after: index)
                }
                
                let textContent = String(htmlString[textStart..<index]).trimmingCharacters(in: .whitespacesAndNewlines)
                if !textContent.isEmpty {
                    let textNode = HTMLNode(tagName: "text", attributes: [:], textContent: textContent)
                    currentNode.addChild(textNode)
                }
            }
        }
        
        return rootNode
    }
    
    /// 查找标签结束位置
    private static func findTagEnd(in string: String, from startIndex: String.Index) -> String.Index {
        var index = startIndex
        while index < string.endIndex {
            if string[index] == ">" {
                return index
            }
            index = string.index(after: index)
        }
        return string.endIndex
    }

    /// 解析HTML标签中的属性
    /// - Parameters:
    ///   - string: 包含属性的字符串
    ///   - attributes: 存储解析结果的属性字典
    /// - Returns: 解析完属性后的剩余字符串
    private static func parseAttributes(from string: String, attributes: inout HTMLAttributes) -> String {
        var remainingString = string.trimmingCharacters(in: .whitespacesAndNewlines)
        var index = remainingString.startIndex
        
        while index < remainingString.endIndex {
            // 检查是否到达标签结束
            if remainingString[index] == ">" {
                return String(remainingString[index...])
            }
            
            // 跳过空白字符
            if remainingString[index].isWhitespace {
                index = remainingString.index(after: index)
                continue
            }
            
            // 解析属性名
            let nameStart = index
            while index < remainingString.endIndex && !"= >/".contains(remainingString[index]) && !remainingString[index].isWhitespace {
                index = remainingString.index(after: index)
            }
            
            let name = String(remainingString[nameStart..<index]).trimmingCharacters(in: .whitespacesAndNewlines)
            
            // 跳过空白字符
            while index < remainingString.endIndex && remainingString[index].isWhitespace {
                index = remainingString.index(after: index)
            }
            
            // 检查是否有等号
            if index < remainingString.endIndex && remainingString[index] == "=" {
                index = remainingString.index(after: index)
                
                // 跳过空白字符
                while index < remainingString.endIndex && remainingString[index].isWhitespace {
                    index = remainingString.index(after: index)
                }
                
                // 解析属性值
                var value = ""
                if index < remainingString.endIndex && (remainingString[index] == "\"" || remainingString[index] == "'") {
                    let quoteChar = remainingString[index]
                    index = remainingString.index(after: index)
                    
                    let valueStart = index
                    while index < remainingString.endIndex && remainingString[index] != quoteChar {
                        index = remainingString.index(after: index)
                    }
                    
                    value = String(remainingString[valueStart..<index])
                    
                    if index < remainingString.endIndex && remainingString[index] == quoteChar {
                        index = remainingString.index(after: index)
                    }
                } else {
                    // 无引号属性值
                    let valueStart = index
                    while index < remainingString.endIndex && !">/ ".contains(remainingString[index]) && !remainingString[index].isWhitespace {
                        index = remainingString.index(after: index)
                    }
                    
                    value = String(remainingString[valueStart..<index])
                }
                
                // 存储属性（键转为小写以确保一致性）
                if !name.isEmpty {
                    attributes[name.lowercased()] = value
                }
            } else {
                // 布尔属性（没有值的属性）
                if !name.isEmpty {
                    attributes[name.lowercased()] = ""
                }
            }
            
            // 跳过空白字符
            while index < remainingString.endIndex && remainingString[index].isWhitespace {
                index = remainingString.index(after: index)
            }
        }
        
        return ""
    }
}