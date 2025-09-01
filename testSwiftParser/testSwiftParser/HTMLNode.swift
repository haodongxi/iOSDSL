//
//  HTMLNode.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import Foundation

/// HTML节点类型枚举
enum HTMLNodeType {
    case view
    case text
    case button
    case image
    case list
    case unknown
}

/// HTML属性字典类型
typealias HTMLAttributes = [String: String]

/// HTML节点类，表示HTML文档中的一个元素
class HTMLNode {
    /// 节点类型
    let type: HTMLNodeType
    /// 节点名称
    let tagName: String
    /// 节点属性
    let attributes: HTMLAttributes
    /// 节点文本内容
    var textContent: String?
    /// 子节点列表
    var children: [HTMLNode] = []
    /// 父节点引用
    weak var parent: HTMLNode?
    
    /// 初始化一个HTML节点
    /// - Parameters:
    ///   - tagName: 标签名称
    ///   - attributes: 属性字典
    ///   - textContent: 文本内容
    init(tagName: String, attributes: HTMLAttributes = [:], textContent: String? = nil) {
        self.tagName = tagName
        self.attributes = attributes
        self.textContent = textContent
        
        // 根据标签名称确定节点类型
        switch tagName.lowercased() {
        case "view":
            self.type = .view
        case "text":
            self.type = .text
        case "button":
            self.type = .button
        case "image":
            self.type = .image
        case "list":
            self.type = .list
        default:
            self.type = .unknown
        }
    }
    
    /// 添加子节点
    /// - Parameter child: 要添加的子节点
    func addChild(_ child: HTMLNode) {
        children.append(child)
        child.parent = self
    }
    
    /// 查找属性值
    /// - Parameter key: 属性名
    /// - Returns: 属性值，如果不存在则返回nil
    func attribute(forKey key: String) -> String? {
        return attributes[key.lowercased()]
    }
}