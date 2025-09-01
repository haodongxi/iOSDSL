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

        // 设置绝对定位属性
        applyPositioningAttributes(to: view, with: node)

        // 添加子视图
        for child in node.children {
            let childView = renderNode(child)
            view.addSubview(childView)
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

        // 设置绝对定位属性
        applyPositioningAttributes(to: label, with: node)

        // 如果没有设置宽高，则自动调整大小
        if label.frame.width == 0 || label.frame.height == 0 {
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

        // 设置绝对定位属性
        applyPositioningAttributes(to: button, with: node)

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

        // 设置绝对定位属性
        applyPositioningAttributes(to: imageView, with: node)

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

    /// 应用绝对定位属性到视图（支持 top, left, bottom, right）
    /// - Parameters:
    ///   - view: 要应用定位属性的视图
    ///   - node: HTML节点，包含定位属性
    private static func applyPositioningAttributes(to view: UIView, with node: HTMLNode) {
        // 设置frame定位（更简单可靠的方式）
        var frame = view.frame

        // 获取父视图尺寸（用于计算 bottom 和 right）
        let parentFrame = view.superview?.frame ?? CGRect.zero

        // 优先级顺序：top > left > bottom > right

        // 1. 垂直位置：top > bottom
        if let top = node.attribute(forKey: "top"), let topValue = Double(top) {
            frame.origin.y = CGFloat(topValue)
        } else if let bottom = node.attribute(forKey: "bottom"), let bottomValue = Double(bottom) {
            // bottom: 从父视图底部向上的距离
            frame.origin.y = parentFrame.height - frame.height - CGFloat(bottomValue)
        }

        // 2. 水平位置：left > right
        if let left = node.attribute(forKey: "left"), let leftValue = Double(left) {
            frame.origin.x = CGFloat(leftValue)
        } else if let right = node.attribute(forKey: "right"), let rightValue = Double(right) {
            // right: 从父视图右侧向左的距离
            frame.origin.x = parentFrame.width - frame.width - CGFloat(rightValue)
        }

        // 3. 尺寸设置
        if let width = node.attribute(forKey: "width"), let widthValue = Double(width) {
            frame.size.width = CGFloat(widthValue)
        }

        if let height = node.attribute(forKey: "height"), let heightValue = Double(height) {
            frame.size.height = CGFloat(heightValue)
        }

        view.frame = frame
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
