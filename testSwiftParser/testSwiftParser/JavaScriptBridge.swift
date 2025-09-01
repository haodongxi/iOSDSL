//
//  JavaScriptBridge.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import UIKit
import WebKit

/// JavaScript桥接器，提供JavaScript与原生组件的交互功能
class JavaScriptBridge: NSObject {

    /// 单例实例
    static let shared = JavaScriptBridge()

    private override init() {
        super.init()
    }

    /// 根据ID获取组件
    /// - Parameter id: 组件ID
    /// - Returns: 对应的UIView，如果不存在则返回nil
    @objc func getElementById(_ id: String) -> UIView? {
        return HTMLViewRenderer.getComponent(byId: id)
    }

    /// 获取所有注册的组件ID
    /// - Returns: 所有组件ID的数组
    @objc func getAllComponentIds() -> [String] {
        return HTMLViewRenderer.getAllComponentIds()
    }

    /// 设置组件的属性
    /// - Parameters:
    ///   - id: 组件ID
    ///   - property: 属性名
    ///   - value: 属性值
    /// - Returns: 是否设置成功
    @objc func setComponentProperty(_ id: String, property: String, value: Any) -> Bool {
        guard let component = getElementById(id) else {
            print("未找到ID为 \(id) 的组件")
            return false
        }

        switch property.lowercased() {
        case "backgroundcolor", "background-color":
            if let colorString = value as? String {
                component.backgroundColor = UIColor(hex: colorString)
                return true
            }
        case "hidden":
            if let isHidden = value as? Bool {
                component.isHidden = isHidden
                return true
            }
        case "alpha":
            if let alphaValue = value as? Double {
                component.alpha = CGFloat(alphaValue)
                return true
            }
        case "text":
            if let label = component as? UILabel, let text = value as? String {
                label.text = text
                return true
            } else if let button = component as? UIButton, let text = value as? String {
                button.setTitle(text, for: .normal)
                return true
            }
        case "textcolor", "text-color":
            if let label = component as? UILabel, let colorString = value as? String {
                label.textColor = UIColor(hex: colorString)
                return true
            } else if let button = component as? UIButton, let colorString = value as? String {
                button.setTitleColor(UIColor(hex: colorString), for: .normal)
                return true
            }
        default:
            print("不支持的属性: \(property)")
            return false
        }

        print("属性设置失败: \(property) = \(value)")
        return false
    }

    /// 获取组件的属性
    /// - Parameters:
    ///   - id: 组件ID
    ///   - property: 属性名
    /// - Returns: 属性值，如果获取失败则返回nil
    @objc func getComponentProperty(_ id: String, property: String) -> Any? {
        guard let component = getElementById(id) else {
            print("未找到ID为 \(id) 的组件")
            return nil
        }

        switch property.lowercased() {
        case "backgroundcolor", "background-color":
            return component.backgroundColor?.hexString
        case "hidden":
            return component.isHidden
        case "alpha":
            return component.alpha
        case "text":
            if let label = component as? UILabel {
                return label.text
            } else if let button = component as? UIButton {
                return button.title(for: .normal)
            }
        case "textcolor", "text-color":
            if let label = component as? UILabel {
                return label.textColor?.hexString
            } else if let button = component as? UIButton {
                return button.titleColor(for: .normal)?.hexString
            }
        case "frame":
            return [
                "x": component.frame.origin.x,
                "y": component.frame.origin.y,
                "width": component.frame.size.width,
                "height": component.frame.size.height,
            ]
        default:
            print("不支持的属性: \(property)")
            return nil
        }

        return nil
    }

    /// 为组件添加点击事件监听器
    /// - Parameters:
    ///   - id: 组件ID
    ///   - action: 点击事件的JavaScript函数名
    /// - Returns: 是否添加成功
    @objc func addEventListener(_ id: String, event: String, action: String) -> Bool {
        guard let component = getElementById(id) else {
            print("未找到ID为 \(id) 的组件")
            return false
        }

        switch event.lowercased() {
        case "click", "tap":
            if let button = component as? UIButton {
                // 为按钮添加点击事件
                button.addTarget(
                    self, action: #selector(handleButtonClick(_:)), for: .touchUpInside)
                // 将JavaScript函数名存储在tag中
                button.tag = action.hashValue
                return true
            } else {
                // 为其他视图添加手势识别器
                let tapGesture = UITapGestureRecognizer(
                    target: self, action: #selector(handleViewTap(_:)))
                component.addGestureRecognizer(tapGesture)
                component.isUserInteractionEnabled = true
                // 使用关联对象存储JavaScript函数名
                objc_setAssociatedObject(
                    component, &AssociatedKeys.jsActionKey, action,
                    .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                return true
            }
        default:
            print("不支持的事件类型: \(event)")
            return false
        }
    }

    /// 处理按钮点击事件
    @objc private func handleButtonClick(_ sender: UIButton) {
        let actionHash = sender.tag
        print("按钮点击事件触发，JavaScript函数哈希: \(actionHash)")
        // 这里可以调用JavaScript函数或发送通知
        NotificationCenter.default.post(name: .jsButtonClicked, object: actionHash)
    }

    /// 处理视图点击事件
    @objc private func handleViewTap(_ sender: UITapGestureRecognizer) {
        if let view = sender.view,
            let action = objc_getAssociatedObject(view, &AssociatedKeys.jsActionKey) as? String
        {
            print("视图点击事件触发，JavaScript函数: \(action)")
            // 这里可以调用JavaScript函数或发送通知
            NotificationCenter.default.post(name: .jsViewTapped, object: action)
        }
    }
}

// MARK: - 辅助扩展和常量

/// 关联对象的键
private struct AssociatedKeys {
    static var jsActionKey: UInt8 = 0
}

/// 通知名称
extension Notification.Name {
    static let jsButtonClicked = Notification.Name("jsButtonClicked")
    static let jsViewTapped = Notification.Name("jsViewTapped")
}
