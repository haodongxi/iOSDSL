//
//  HTMLViewRenderer.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import ObjectiveC
import UIKit

/// HTML视图渲染器，将HTMLNode树转换为 iOS原生组件
class HTMLViewRenderer: NSObject {

    // 关联对象的键
    private static var dataSourceKey: UInt8 = 0
    private static var delegateKey: UInt8 = 1

    // 存储所有带ID的组件，用于JavaScript访问
    private static var componentRegistry: [String: UIView] = [:]

    /// 获取注册的组件
    /// - Parameter id: 组件ID
    /// - Returns: 对应的UIView，如果不存在则返回nil
    static func getComponent(byId id: String) -> UIView? {
        return componentRegistry[id]
    }

    /// 获取所有注册的组件ID
    /// - Returns: 所有组件ID的数组
    static func getAllComponentIds() -> [String] {
        return Array(componentRegistry.keys)
    }

    /// 清除组件注册表（适用于重新渲染时）
    static func clearComponentRegistry() {
        componentRegistry.removeAll()
    }

    /// 为视图设置ID并注册到组件注册表
    /// - Parameters:
    ///   - view: 要设置ID的视图
    ///   - node: HTML节点，包含id属性
    private static func applyComponentId(to view: UIView, with node: HTMLNode) {
        if let id = node.attribute(forKey: "id") {
            // 使用accessibilityIdentifier存储ID
            view.accessibilityIdentifier = id
            // 注册到组件注册表
            componentRegistry[id] = view
            print("组件注册成功: id=\(id), type=\(type(of: view))")
        }
    }

    /// 处理按钮点击事件的内部类
    private class ButtonActionHandler: NSObject {
        @objc func handleClick(_ sender: UIButton) {
            if let action = sender.accessibilityIdentifier {
                print("Button clicked with action: \(action)")
                // 这里可以根据action执行相应的操作
            }
        }
    }

    // 单例实例用于处理按钮点击
    private static let buttonHandler = ButtonActionHandler()

    /// 异步加载网络图片的辅助方法
    private static func loadImageAsync(from url: URL, into imageView: UIImageView) {
        // 在背景线程中加载图片
        URLSession.shared.dataTask(with: url) { data, response, error in
            // 检查是否有错误或数据
            guard let data = data, error == nil else {
                print("图片加载失败: \(error?.localizedDescription ?? "未知错误")")
                return
            }

            // 创建图片
            guard let image = UIImage(data: data) else {
                print("无法从数据创建图片")
                return
            }

            // 在主线程中更新UI
            DispatchQueue.main.async {
                imageView.image = image
            }
        }.resume()
    }

    /// 将HTML节点转换为iOS视图
    /// - Parameter node: HTML节点
    /// - Returns: 转换后的UIView
    static func renderNode(_ node: HTMLNode) -> UIView {
        switch node.type {
        case .view:
            return renderView(node)
        case .text:
            return renderText(node)
        case .button:
            return renderButton(node)
        case .image:
            return renderImage(node)
        case .list:
            return renderList(node)
        default:
            return UIView()  // 未知类型返回空视图
        }
    }

    /// 渲染view标签为UIView
    private static func renderView(_ node: HTMLNode) -> UIView {
        let view = UIView()

        // 设置视图属性
        if let backgroundColor = node.attribute(forKey: "background-color") {
            view.backgroundColor = UIColor(hex: backgroundColor)
        }

        // 设置组件ID
        applyComponentId(to: view, with: node)

        // 检查是否设置了明确的宽高
        let hasExplicitWidth = node.attribute(forKey: "width") != nil
        let hasExplicitHeight = node.attribute(forKey: "height") != nil

        // 添加子视图（先添加，再设置约束）
        for child in node.children {
            let childView = renderNode(child)
            view.addSubview(childView)

            // 在子视图添加到父视图后再设置约束
            let childHasExplicitWidth = child.attribute(forKey: "width") != nil
            let childHasExplicitHeight = child.attribute(forKey: "height") != nil
            applyViewSizeAndPositioning(
                to: childView, with: child, hasExplicitWidth: childHasExplicitWidth,
                hasExplicitHeight: childHasExplicitHeight)
        }

        // 最后设置父视图的约束（如果有父视图的话）
        if view.superview != nil {
            applyViewSizeAndPositioning(
                to: view, with: node, hasExplicitWidth: hasExplicitWidth,
                hasExplicitHeight: hasExplicitHeight)
        }

        return view
    }

    /// 渲染text标签为UILabel
    private static func renderText(_ node: HTMLNode) -> UIView {
        let label = UILabel()
        label.text = node.textContent ?? ""

        // 设置文本属性
        if let fontSize = node.attribute(forKey: "font-size"), let size = Double(fontSize) {
            label.font = UIFont.systemFont(ofSize: CGFloat(size))
        }

        if let textColor = node.attribute(forKey: "text-color") {
            label.textColor = UIColor(hex: textColor)
        }

        if let textAlign = node.attribute(forKey: "text-align") {
            switch textAlign {
            case "center":
                label.textAlignment = .center
            case "right":
                label.textAlignment = .right
            default:
                label.textAlignment = .left
            }
        }

        label.numberOfLines = 0

        // 设置组件ID
        applyComponentId(to: label, with: node)

        // 检查是否设置了明确的宽高
        let hasExplicitWidth = node.attribute(forKey: "width") != nil
        let hasExplicitHeight = node.attribute(forKey: "height") != nil

        // 应用尺寸和定位逻辑：优先使用设置的width/height，否则被内容撑开
        if hasExplicitWidth || hasExplicitHeight {
            applyConstraintBasedSizing(
                to: label, with: node, hasExplicitWidth: hasExplicitWidth,
                hasExplicitHeight: hasExplicitHeight)
        } else {
            // 没有设置尺寸时，使用传统的frame布局并自动调整大小
            applyPositioningAttributes(to: label, with: node)
            label.sizeToFit()
        }

        return label
    }

    /// 渲染button标签为UIButton
    private static func renderButton(_ node: HTMLNode) -> UIView {
        let button = UIButton(type: .system)
        button.setTitle(node.textContent ?? "Button", for: .normal)

        // 设置按钮属性
        if let backgroundColor = node.attribute(forKey: "background-color") {
            button.backgroundColor = UIColor(hex: backgroundColor)
        }

        if let textColor = node.attribute(forKey: "text-color") {
            button.setTitleColor(UIColor(hex: textColor), for: .normal)
        }

        if let fontSize = node.attribute(forKey: "font-size"), let size = Double(fontSize) {
            button.titleLabel?.font = UIFont.systemFont(ofSize: CGFloat(size))
        }

        // 设置点击事件
        if let action = node.attribute(forKey: "on-click") {
            button.addTarget(
                HTMLViewRenderer.buttonHandler,
                action: #selector(HTMLViewRenderer.ButtonActionHandler.handleClick(_:)),
                for: .touchUpInside)
            // 注意：这里不能直接覆盖accessibilityIdentifier，需要特殊处理
            if node.attribute(forKey: "id") == nil {
                button.accessibilityIdentifier = action  // 只有在没有id时才使用action
            }
        }

        // 设置组件ID（必须在设置 action 之后）
        applyComponentId(to: button, with: node)

        // 检查是否设置了明确的宽高
        let hasExplicitWidth = node.attribute(forKey: "width") != nil
        let hasExplicitHeight = node.attribute(forKey: "height") != nil

        // 应用尺寸和定位逻辑：优先使用设置的width/height，否则根据内容自适应
        if hasExplicitWidth || hasExplicitHeight {
            applyConstraintBasedSizing(
                to: button, with: node, hasExplicitWidth: hasExplicitWidth,
                hasExplicitHeight: hasExplicitHeight)
        } else {
            // 没有设置尺寸时，使用传统的frame布局并自动调整大小
            applyPositioningAttributes(to: button, with: node)
            button.sizeToFit()
        }

        return button
    }

    /// 渲染image标签为UIImageView
    private static func renderImage(_ node: HTMLNode) -> UIView {
        let imageView = UIImageView()

        // 设置图片
        if let src = node.attribute(forKey: "src") {
            // 优先尝试从本地资源加载
            if let image = UIImage(named: src) {
                imageView.image = image
            } else if let url = URL(string: src) {
                // 使用异步方式加载网络图片
                loadImageAsync(from: url, into: imageView)
            }
        }

        imageView.contentMode = .scaleAspectFit

        // 设置组件ID
        applyComponentId(to: imageView, with: node)

        // 检查是否设置了明确的宽高
        let hasExplicitWidth = node.attribute(forKey: "width") != nil
        let hasExplicitHeight = node.attribute(forKey: "height") != nil

        // 应用尺寸和定位逻辑：优先使用设置的width/height，否则根据图片内容自适应
        if hasExplicitWidth || hasExplicitHeight {
            applyConstraintBasedSizing(
                to: imageView, with: node, hasExplicitWidth: hasExplicitWidth,
                hasExplicitHeight: hasExplicitHeight)
        } else {
            // 没有设置尺寸时，使用传统的frame布局
            applyPositioningAttributes(to: imageView, with: node)
        }

        return imageView
    }

    /// 渲染list标签为UITableView
    private static func renderList(_ node: HTMLNode) -> UIView {
        let tableView = UITableView(frame: .zero, style: .plain)

        // 创建数据源和代理实例
        let dataSource = ListDataSource(items: node.children)
        let delegate = ListDelegate()

        // 使用关联对象来保持引用，避免被释放
        objc_setAssociatedObject(
            tableView, &dataSourceKey, dataSource, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(
            tableView, &delegateKey, delegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        tableView.dataSource = dataSource
        tableView.delegate = delegate

        // 配置表格视图
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.separatorStyle = .none  // 移除分割线
        tableView.estimatedRowHeight = 60.0  // 估计行高
        tableView.rowHeight = UITableView.automaticDimension  // 自动高度

        // 设置组件ID
        applyComponentId(to: tableView, with: node)

        // 设置绝对定位属性
        applyPositioningAttributes(to: tableView, with: node)

        return tableView
    }

    /// 专为列表项渲染的方法，避免绝对定位冲突
    static func renderListItem(_ node: HTMLNode) -> UIView {
        switch node.type {
        case .view:
            return renderListItemView(node)
        case .text:
            return renderListItemText(node)
        case .button:
            return renderListItemButton(node)
        case .image:
            return renderListItemImage(node)
        default:
            return UIView()  // 未知类型返回空视图
        }
    }

    /// 渲染列表项中的view标签
    static func renderListItemView(_ node: HTMLNode) -> UIView {
        let view = UIView()

        // 设置背景色
        if let backgroundColor = node.attribute(forKey: "background-color") {
            view.backgroundColor = UIColor(hex: backgroundColor)
        }

        // 设置组件ID
        applyComponentId(to: view, with: node)

        // 智能布局策略：父约束优先，无约束则由子撑开
        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            // 父约束优先：有明确高度
            view.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)).isActive = true
        } else {
            // 无约束则由子撑开：设置内容优先级
            view.setContentHuggingPriority(.required, for: .vertical)
            view.setContentCompressionResistancePriority(.required, for: .vertical)
        }

        // 处理子视图
        var lastBottomAnchor: NSLayoutYAxisAnchor = view.topAnchor
        var lastBottomConstant: CGFloat = 0

        // 添加子视图
        for child in node.children {
            let childView = renderListItem(child)
            view.addSubview(childView)

            // 使用智能布局策略
            applySmartLayoutConstraints(to: childView, with: child, in: view)

            // 如果容器没有明确高度，需要建立垂直链式约束
            if node.attribute(forKey: "height") == nil {
                // 如果子视图没有top属性，就使用链式布局
                if child.attribute(forKey: "top") == nil {
                    childView.topAnchor.constraint(
                        equalTo: lastBottomAnchor, constant: lastBottomConstant + 5
                    ).isActive = true
                    lastBottomAnchor = childView.bottomAnchor
                    lastBottomConstant = 0
                }
            }
        }

        // 如果容器没有明确高度，设置底部约束
        if node.attribute(forKey: "height") == nil && !node.children.isEmpty {
            view.bottomAnchor.constraint(
                greaterThanOrEqualTo: lastBottomAnchor, constant: 5
            ).isActive = true
        }

        return view
    }

    /// 渲染列表项中的text标签
    static func renderListItemText(_ node: HTMLNode) -> UIView {
        let label = UILabel()
        label.text = node.textContent ?? ""

        // 设置文本属性
        if let fontSize = node.attribute(forKey: "font-size"), let size = Double(fontSize) {
            label.font = UIFont.systemFont(ofSize: CGFloat(size))
        }

        if let textColor = node.attribute(forKey: "text-color") {
            label.textColor = UIColor(hex: textColor)
        }

        if let textAlign = node.attribute(forKey: "text-align") {
            switch textAlign {
            case "center":
                label.textAlignment = .center
            case "right":
                label.textAlignment = .right
            default:
                label.textAlignment = .left
            }
        }

        label.numberOfLines = 0

        // 设置组件ID
        applyComponentId(to: label, with: node)

        // 智能布局策略：父约束优先，无约束则由子撑开
        // 文本默认应该自适应内容，除非有明确的尺寸设置
        if let width = node.attribute(forKey: "width"), let widthValue = Double(width) {
            label.widthAnchor.constraint(equalToConstant: CGFloat(widthValue)).isActive = true
        } else {
            label.setContentHuggingPriority(.required, for: .horizontal)
            label.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            label.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)).isActive = true
        } else {
            label.setContentHuggingPriority(.required, for: .vertical)
            label.setContentCompressionResistancePriority(.required, for: .vertical)
        }

        return label
    }

    /// 渲染列表项中的button标签
    static func renderListItemButton(_ node: HTMLNode) -> UIView {
        let button = UIButton(type: .system)
        button.setTitle(node.textContent ?? "Button", for: .normal)

        // 设置按钮属性
        if let backgroundColor = node.attribute(forKey: "background-color") {
            button.backgroundColor = UIColor(hex: backgroundColor)
        }

        if let textColor = node.attribute(forKey: "text-color") {
            button.setTitleColor(UIColor(hex: textColor), for: .normal)
        }

        if let fontSize = node.attribute(forKey: "font-size"), let size = Double(fontSize) {
            button.titleLabel?.font = UIFont.systemFont(ofSize: CGFloat(size))
        }

        // 设置点击事件
        if let action = node.attribute(forKey: "on-click") {
            button.addTarget(
                HTMLViewRenderer.buttonHandler,
                action: #selector(HTMLViewRenderer.ButtonActionHandler.handleClick(_:)),
                for: .touchUpInside)
            // 注意：如果有id属性，优先使用id，否则使用action
            if node.attribute(forKey: "id") == nil {
                button.accessibilityIdentifier = action
            }
        }

        // 设置组件ID
        applyComponentId(to: button, with: node)

        // 智能布局策略：父约束优先，无约束则由子撑开
        if let width = node.attribute(forKey: "width"), let widthValue = Double(width) {
            button.widthAnchor.constraint(equalToConstant: CGFloat(widthValue)).isActive = true
        } else {
            // 按钮默认根据文本内容自适应
            button.setContentHuggingPriority(.required, for: .horizontal)
            button.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            button.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)).isActive = true
        } else {
            // 按钮默认根据文本内容自适应
            button.setContentHuggingPriority(.required, for: .vertical)
            button.setContentCompressionResistancePriority(.required, for: .vertical)
        }

        return button
    }

    /// 渲染列表项中的image标签
    static func renderListItemImage(_ node: HTMLNode) -> UIView {
        let imageView = UIImageView()

        // 设置图片
        if let src = node.attribute(forKey: "src") {
            // 优先尝试从本地资源加载
            if let image = UIImage(named: src) {
                imageView.image = image
            } else if let url = URL(string: src) {
                // 使用异步方式加载网络图片
                loadImageAsync(from: url, into: imageView)
            }
        }

        imageView.contentMode = .scaleAspectFit

        // 设置组件ID
        applyComponentId(to: imageView, with: node)

        // 智能布局策略：父约束优先，无约束则由子撑开
        if let width = node.attribute(forKey: "width"), let widthValue = Double(width) {
            imageView.widthAnchor.constraint(equalToConstant: CGFloat(widthValue)).isActive = true
        } else {
            // 图片默认根据内容自适应，但设置合理的优先级
            imageView.setContentHuggingPriority(.defaultLow, for: .horizontal)
            imageView.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            imageView.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)).isActive = true
        } else {
            // 图片默认根据内容自适应，但设置合理的优先级
            imageView.setContentHuggingPriority(.defaultLow, for: .vertical)
            imageView.setContentCompressionResistancePriority(.required, for: .vertical)
        }

        return imageView
    }

    /// 智能布局策略：父约束优先，无约束则由子撑开
    /// 支持绝对定位属性：top > left > bottom > right（优先级顺序）
    static func applySmartLayoutConstraints(
        to view: UIView, with node: HTMLNode, in containerView: UIView
    ) {
        view.translatesAutoresizingMaskIntoConstraints = false

        // 父约束优先：如果HTML中指定了尺寸，优先使用
        var hasExplicitWidth = false
        var hasExplicitHeight = false
        var hasPositionConstraints = false

        // 1. 垂直位置约束：top > bottom（优先级顺序）
        if let top = node.attribute(forKey: "top"), let topValue = Double(top) {
            view.topAnchor.constraint(
                equalTo: containerView.topAnchor, constant: CGFloat(topValue)
            ).isActive = true
            hasPositionConstraints = true
        } else if let bottom = node.attribute(forKey: "bottom"), let bottomValue = Double(bottom) {
            view.bottomAnchor.constraint(
                equalTo: containerView.bottomAnchor, constant: -CGFloat(bottomValue)
            ).isActive = true
            hasPositionConstraints = true
        }

        // 2. 水平位置约束：left > right（优先级顺序）
        if let left = node.attribute(forKey: "left"), let leftValue = Double(left) {
            view.leadingAnchor.constraint(
                equalTo: containerView.leadingAnchor, constant: CGFloat(leftValue)
            ).isActive = true
            hasPositionConstraints = true
        } else if let right = node.attribute(forKey: "right"), let rightValue = Double(right) {
            view.trailingAnchor.constraint(
                equalTo: containerView.trailingAnchor, constant: -CGFloat(rightValue)
            ).isActive = true
            hasPositionConstraints = true
        }

        // 如果没有任何位置约束，使用默认位置（左上角）
        if !hasPositionConstraints {
            view.leadingAnchor.constraint(equalTo: containerView.leadingAnchor).isActive = true
            view.topAnchor.constraint(equalTo: containerView.topAnchor).isActive = true
        }

        // 3. 尺寸约束：父约束优先
        if let width = node.attribute(forKey: "width"), let widthValue = Double(width) {
            view.widthAnchor.constraint(equalToConstant: CGFloat(widthValue)).isActive = true
            hasExplicitWidth = true
        }

        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            view.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)).isActive = true
            hasExplicitHeight = true
        }

        // 4. 无约束则由子撑开：为没有明确尺寸的维度设置内容优先级
        if !hasExplicitWidth {
            view.setContentHuggingPriority(.required, for: .horizontal)
            view.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        if !hasExplicitHeight {
            view.setContentHuggingPriority(.required, for: .vertical)
            view.setContentCompressionResistancePriority(.required, for: .vertical)
        }
    }

    /// 统一的Auto Layout约束应用方法（支持绝对布局 > 相对布局优先级）
    /// - Parameters:
    ///   - view: 要应用属性的视图
    ///   - node: HTML节点，包含属性
    ///   - hasExplicitWidth: 是否设置了明确的宽度
    ///   - hasExplicitHeight: 是否设置了明确的高度
    private static func applyViewSizeAndPositioning(
        to view: UIView, with node: HTMLNode, hasExplicitWidth: Bool, hasExplicitHeight: Bool
    ) {
        view.translatesAutoresizingMaskIntoConstraints = false

        guard let superview = view.superview else { return }

        var constraints: [NSLayoutConstraint] = []

        // 1. 绝对定位优先级最高：top > bottom, left > right
        var hasAbsolutePositioning = false

        if let top = node.attribute(forKey: "top"), let topValue = Double(top) {
            constraints.append(
                view.topAnchor.constraint(equalTo: superview.topAnchor, constant: CGFloat(topValue))
            )
            hasAbsolutePositioning = true
        } else if let bottom = node.attribute(forKey: "bottom"), let bottomValue = Double(bottom) {
            constraints.append(
                view.bottomAnchor.constraint(
                    equalTo: superview.bottomAnchor, constant: -CGFloat(bottomValue)))
            hasAbsolutePositioning = true
        }

        if let left = node.attribute(forKey: "left"), let leftValue = Double(left) {
            constraints.append(
                view.leadingAnchor.constraint(
                    equalTo: superview.leadingAnchor, constant: CGFloat(leftValue)))
            hasAbsolutePositioning = true
        } else if let right = node.attribute(forKey: "right"), let rightValue = Double(right) {
            constraints.append(
                view.trailingAnchor.constraint(
                    equalTo: superview.trailingAnchor, constant: -CGFloat(rightValue)))
            hasAbsolutePositioning = true
        }

        // 2. 绝对尺寸优先级最高
        var hasAbsoluteSize = false

        if hasExplicitWidth {
            if let width = node.attribute(forKey: "width"), !width.hasSuffix("%"),
                let widthValue = Double(width)
            {
                constraints.append(
                    view.widthAnchor.constraint(equalToConstant: CGFloat(widthValue)))
                hasAbsoluteSize = true
            }
        }

        if hasExplicitHeight {
            if let height = node.attribute(forKey: "height"), !height.hasSuffix("%"),
                let heightValue = Double(height)
            {
                constraints.append(
                    view.heightAnchor.constraint(equalToConstant: CGFloat(heightValue)))
                hasAbsoluteSize = true
            }
        }

        // 3. 如果没有绝对定位，应用相对布局（margin等）
        if !hasAbsolutePositioning {
            print("应用相对定位给 \(node.tagName), id: \(node.attribute(forKey: "id") ?? "无ID")")
            applyRelativePositioning(
                to: view, with: node, constraints: &constraints, superview: superview)
        } else {
            print("跳过相对定位（已有绝对定位）: \(node.tagName), id: \(node.attribute(forKey: "id") ?? "无ID")")
        }

        // 4. 如果没有绝对尺寸，应用相对尺寸（flex、百分比等）
        if !hasAbsoluteSize {
            print("应用相对尺寸给 \(node.tagName), id: \(node.attribute(forKey: "id") ?? "无ID")")
            applyRelativeSizing(
                to: view, with: node, constraints: &constraints, superview: superview)
        } else {
            print("跳过相对尺寸（已有绝对尺寸）: \(node.tagName), id: \(node.attribute(forKey: "id") ?? "无ID")")
        }

        // 5. 激活约束
        NSLayoutConstraint.activate(constraints)

        // 6. 为没有明确尺寸的组件设置内容优先级
        if !hasExplicitWidth && !hasRelativeWidth(node) {
            view.setContentHuggingPriority(.required, for: .horizontal)
            view.setContentCompressionResistancePriority(.required, for: .horizontal)
        }

        if !hasExplicitHeight && !hasRelativeHeight(node) {
            view.setContentHuggingPriority(.required, for: .vertical)
            view.setContentCompressionResistancePriority(.required, for: .vertical)
        }
    }

    /// 统一的约束布局方法（替代原来的 applyConstraintBasedSizing）
    /// - Parameters:
    ///   - view: 要应用约束的视图
    ///   - node: HTML节点，包含属性
    ///   - hasExplicitWidth: 是否设置了明确的宽度
    ///   - hasExplicitHeight: 是否设置了明确的高度
    private static func applyConstraintBasedSizing(
        to view: UIView, with node: HTMLNode, hasExplicitWidth: Bool, hasExplicitHeight: Bool
    ) {
        // 直接复用统一的布局方法
        applyViewSizeAndPositioning(
            to: view, with: node, hasExplicitWidth: hasExplicitWidth,
            hasExplicitHeight: hasExplicitHeight)
    }

    /// 统一使用Auto Layout的定位方法（替代原来的frame布局）
    /// - Parameters:
    ///   - view: 要应用定位属性的视图
    ///   - node: HTML节点，包含定位属性
    private static func applyPositioningAttributes(to view: UIView, with node: HTMLNode) {
        // 统一使用Auto Layout约束系统
        let hasExplicitWidth = node.attribute(forKey: "width") != nil
        let hasExplicitHeight = node.attribute(forKey: "height") != nil

        applyViewSizeAndPositioning(
            to: view, with: node, hasExplicitWidth: hasExplicitWidth,
            hasExplicitHeight: hasExplicitHeight)
    }

    // MARK: - 相对布局辅助方法

    /// 应用相对定位（margin等）
    /// - Parameters:
    ///   - view: 要应用约束的视图
    ///   - node: HTML节点
    ///   - constraints: 约束数组（引用传递）
    ///   - superview: 父视图
    private static func applyRelativePositioning(
        to view: UIView, with node: HTMLNode, constraints: inout [NSLayoutConstraint],
        superview: UIView
    ) {
        var hasMarginConstraint = false
        let nodeId = node.attribute(forKey: "id") ?? "无ID"

        print("  开始处理相对定位: \(node.tagName)[\(nodeId)]")

        // 检查margin属性
        let margin = node.attribute(forKey: "margin")
        let marginTop = node.attribute(forKey: "margin-top")
        let marginLeft = node.attribute(forKey: "margin-left")
        let marginBottom = node.attribute(forKey: "margin-bottom")
        let marginRight = node.attribute(forKey: "margin-right")

        print(
            "    margin属性: margin=\(margin ?? "nil"), top=\(marginTop ?? "nil"), left=\(marginLeft ?? "nil"), bottom=\(marginBottom ?? "nil"), right=\(marginRight ?? "nil")"
        )

        // 处理统一的margin属性（优先级最高）
        if let margin = margin, let marginValue = Double(margin) {
            print("    应用统一margin: \(marginValue)")
            constraints.append(
                view.topAnchor.constraint(
                    equalTo: superview.topAnchor, constant: CGFloat(marginValue))
            )
            constraints.append(
                view.leadingAnchor.constraint(
                    equalTo: superview.leadingAnchor, constant: CGFloat(marginValue))
            )
            constraints.append(
                view.bottomAnchor.constraint(
                    equalTo: superview.bottomAnchor, constant: -CGFloat(marginValue))
            )
            constraints.append(
                view.trailingAnchor.constraint(
                    equalTo: superview.trailingAnchor, constant: -CGFloat(marginValue))
            )
            hasMarginConstraint = true
        } else {
            // 分别处理各个方向的margin
            let marginTopValue = Double(marginTop ?? "0") ?? 0
            let marginLeftValue = Double(marginLeft ?? "0") ?? 0
            let marginBottomValue = Double(marginBottom ?? "0") ?? 0
            let marginRightValue = Double(marginRight ?? "0") ?? 0

            print(
                "    margin值: top=\(marginTopValue), left=\(marginLeftValue), bottom=\(marginBottomValue), right=\(marginRightValue)"
            )

            // 只有在有margin值时才添加约束
            if marginTopValue > 0 || marginLeftValue > 0 || marginBottomValue > 0
                || marginRightValue > 0
            {
                print("    应用各方向margin约束")
                constraints.append(
                    view.topAnchor.constraint(
                        equalTo: superview.topAnchor, constant: CGFloat(marginTopValue))
                )
                constraints.append(
                    view.leadingAnchor.constraint(
                        equalTo: superview.leadingAnchor, constant: CGFloat(marginLeftValue))
                )
                if marginBottomValue > 0 {
                    constraints.append(
                        view.bottomAnchor.constraint(
                            equalTo: superview.bottomAnchor, constant: -CGFloat(marginBottomValue))
                    )
                }
                if marginRightValue > 0 {
                    constraints.append(
                        view.trailingAnchor.constraint(
                            equalTo: superview.trailingAnchor, constant: -CGFloat(marginRightValue))
                    )
                }
                hasMarginConstraint = true
            }
        }

        // 处理flex属性（简化版flex布局）
        if let flexDirection = node.attribute(forKey: "flex-direction") {
            if flexDirection == "column" {
                if let justifyContent = node.attribute(forKey: "justify-content"),
                    justifyContent == "center"
                {
                    constraints.append(
                        view.centerYAnchor.constraint(equalTo: superview.centerYAnchor)
                    )
                }
                if let alignItems = node.attribute(forKey: "align-items"), alignItems == "center" {
                    constraints.append(
                        view.centerXAnchor.constraint(equalTo: superview.centerXAnchor)
                    )
                }
            } else if flexDirection == "row" {
                if let justifyContent = node.attribute(forKey: "justify-content"),
                    justifyContent == "center"
                {
                    constraints.append(
                        view.centerXAnchor.constraint(equalTo: superview.centerXAnchor)
                    )
                }
                if let alignItems = node.attribute(forKey: "align-items"), alignItems == "center" {
                    constraints.append(
                        view.centerYAnchor.constraint(equalTo: superview.centerYAnchor)
                    )
                }
            }
        }

        // 如果没有任何相对定位约束，添加默认的位置约束（左上角）
        if !hasMarginConstraint && node.attribute(forKey: "flex-direction") == nil {
            print("    添加默认左上角约束")
            constraints.append(
                view.topAnchor.constraint(equalTo: superview.topAnchor)
            )
            constraints.append(
                view.leadingAnchor.constraint(equalTo: superview.leadingAnchor)
            )
        } else {
            print(
                "    相对定位约束已应用: hasMargin=\(hasMarginConstraint), hasFlex=\(node.attribute(forKey: "flex-direction") != nil)"
            )
        }
    }

    /// 应用相对尺寸（百分比、flex等）
    /// - Parameters:
    ///   - view: 要应用约束的视图
    ///   - node: HTML节点
    ///   - constraints: 约束数组（引用传递）
    ///   - superview: 父视图
    private static func applyRelativeSizing(
        to view: UIView, with node: HTMLNode, constraints: inout [NSLayoutConstraint],
        superview: UIView
    ) {
        var hasRelativeSize = false

        // 处理百分比宽度
        if let width = node.attribute(forKey: "width"), width.hasSuffix("%") {
            let percentString = String(width.dropLast())
            if let percent = Double(percentString) {
                let multiplier = percent / 100.0
                constraints.append(
                    view.widthAnchor.constraint(
                        equalTo: superview.widthAnchor, multiplier: CGFloat(multiplier))
                )
                hasRelativeSize = true
                print("应用百分比宽度: \(percent)% 给 \(node.tagName)")
            }
        }

        // 处理百分比高度
        if let height = node.attribute(forKey: "height"), height.hasSuffix("%") {
            let percentString = String(height.dropLast())
            if let percent = Double(percentString) {
                let multiplier = percent / 100.0
                constraints.append(
                    view.heightAnchor.constraint(
                        equalTo: superview.heightAnchor, multiplier: CGFloat(multiplier))
                )
                hasRelativeSize = true
                print("应用百分比高度: \(percent)% 给 \(node.tagName)")
            }
        }

        // 处理flex属性的尺寸
        if let flex = node.attribute(forKey: "flex"), let flexValue = Double(flex) {
            // 简化的flex实现：flex值作为权重
            if flexValue > 0 {
                constraints.append(
                    view.widthAnchor.constraint(greaterThanOrEqualToConstant: 0)
                )
                view.setContentHuggingPriority(
                    .init(Float(1000 - flexValue * 100)), for: .horizontal)
                view.setContentCompressionResistancePriority(
                    .init(Float(1000 - flexValue * 100)), for: .horizontal)
                hasRelativeSize = true
            }
        }

        // 处理最小和最大尺寸约束
        if let minWidth = node.attribute(forKey: "min-width"), let minWidthValue = Double(minWidth)
        {
            constraints.append(
                view.widthAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(minWidthValue))
            )
            hasRelativeSize = true
        }

        if let maxWidth = node.attribute(forKey: "max-width"), let maxWidthValue = Double(maxWidth)
        {
            constraints.append(
                view.widthAnchor.constraint(lessThanOrEqualToConstant: CGFloat(maxWidthValue))
            )
            hasRelativeSize = true
        }

        if let minHeight = node.attribute(forKey: "min-height"),
            let minHeightValue = Double(minHeight)
        {
            constraints.append(
                view.heightAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(minHeightValue))
            )
            hasRelativeSize = true
        }

        if let maxHeight = node.attribute(forKey: "max-height"),
            let maxHeightValue = Double(maxHeight)
        {
            constraints.append(
                view.heightAnchor.constraint(lessThanOrEqualToConstant: CGFloat(maxHeightValue))
            )
            hasRelativeSize = true
        }

        if hasRelativeSize {
            print("应用了相对尺寸给 \(node.tagName)")
        }
    }

    /// 检查是否有相对宽度设置
    /// - Parameter node: HTML节点
    /// - Returns: 是否有相对宽度设置
    private static func hasRelativeWidth(_ node: HTMLNode) -> Bool {
        if let width = node.attribute(forKey: "width"), width.hasSuffix("%") {
            return true
        }
        if node.attribute(forKey: "flex") != nil {
            return true
        }
        if node.attribute(forKey: "min-width") != nil || node.attribute(forKey: "max-width") != nil
        {
            return true
        }
        return false
    }

    /// 检查是否有相对高度设置
    /// - Parameter node: HTML节点
    /// - Returns: 是否有相对高度设置
    private static func hasRelativeHeight(_ node: HTMLNode) -> Bool {
        if let height = node.attribute(forKey: "height"), height.hasSuffix("%") {
            return true
        }
        if node.attribute(forKey: "flex") != nil {
            return true
        }
        if node.attribute(forKey: "min-height") != nil
            || node.attribute(forKey: "max-height") != nil
        {
            return true
        }
        return false
    }
}

/// 列表数据源
class ListDataSource: NSObject, UITableViewDataSource {
    private let items: [HTMLNode]

    init(items: [HTMLNode]) {
        self.items = items
        super.init()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let item = items[indexPath.row]

        // 清空单元格内容
        for subview in cell.contentView.subviews {
            subview.removeFromSuperview()
        }

        // 使用专门的列表项渲染方法，避免绝对定位冲突
        let itemView = HTMLViewRenderer.renderListItem(item)

        // 配置自定义视图的布局
        itemView.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(itemView)

        // 设置约束以支持动态高度
        NSLayoutConstraint.activate([
            itemView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 5),
            itemView.trailingAnchor.constraint(
                equalTo: cell.contentView.trailingAnchor, constant: -5),
            itemView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 2),
            itemView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -2),
        ])

        return cell
    }
}

/// 列表代理
class ListDelegate: NSObject, UITableViewDelegate {
    // 使用自动高度，不需要定义heightForRowAt
    // UITableView.automaticDimension 将自动计算高度
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
