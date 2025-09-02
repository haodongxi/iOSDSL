//
//  ViewController.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        // 设置背景色
        view.backgroundColor = UIColor.white

        // 示例HTML代码 - 简化版本，专门测试相对布局功能
        let htmlString = """
            <view id="main-container" background-color="F0F0F0" width="\(view.frame.size.width)" height="\(view.frame.size.height)">
                <view id="red-box" left="20" top="50" background-color="FF0000" width="100" height="80">
                    <text id="red-text" left="10" top="30" text-color="FFFFFF" font-size="16">红色区域</text>
                </view>
                <view id="green-box" left="150" top="50" background-color="00FF00" width="100" height="80">
                    <text id="green-text" left="10" top="30" text-color="000000" font-size="16">绿色区域</text>
                </view>
                <view id="blue-box" left="20" top="160" background-color="0000FF" width="310" height="120">
                    <text id="blue-title" left="20" top="20" text-color="FFFFFF" font-size="18">蓝色大区域</text>
                    <text id="blue-desc" left="20" top="50" text-color="FFFF00" font-size="14">这是一个复杂的嵌套结构示例</text>
                    <button id="blue-button" left="20" top="80" background-color="FFFFFF" text-color="0000FF" width="80" height="30" on-click="testAction">按钮</button>
                </view>

                <view id="relative-test-container" left="20" top="300" width="310" height="200" background-color="E0E0E0">
                    <text id="relative-title" left="10" top="10" text-color="333333" font-size="16">相对布局测试</text>
                    
                    <view id="margin-box" margin-top="40" margin-left="20" background-color="FFB6C1" width="100" height="40">
                        <text id="margin-text" left="5" top="10" text-color="8B0000" font-size="12">Margin测试</text>
                    </view>
                    
                    <view id="percent-box" left="20" top="100" background-color="98FB98" width="50%" height="30">
                        <text id="percent-text" left="5" top="5" text-color="006400" font-size="11">50%宽度</text>
                    </view>
                    
                    <view id="normal-box" left="20" top="150" background-color="87CEEB" width="120" height="30">
                        <text id="normal-text" left="5" top="5" text-color="000080" font-size="11">普通绝对布局</text>
                    </view>
                </view>

                <image id="baidu-logo" background-color="FFFF00"  src="https://www.baidu.com/img/flexible/logo/pc/result@2.png"  width="30" height="30" top="520" left="20"> </image>

            </view>
            """

        // 解析HTML
        print("\n=== 开始解析HTML ===")
        let rootNode = HTMLParser.parse(htmlString)
        print("解析完成，根节点子节点数量: \(rootNode.children.count)")

        // 输出解析结果用于调试
        printNodeTree(rootNode, level: 0)

        // 清空组件注册表，保证从干净状态开始
        HTMLViewRenderer.clearComponentRegistry()

        // 渲染最外层的view节点
        if let firstChild = rootNode.children.first {
            print("\n=== 开始渲染视图 ===")
            let mainView = HTMLViewRenderer.renderNode(firstChild)
            // 添加到当前视图
            view.addSubview(mainView)

            // 设置主视图的约束，确保它能正确显示
            mainView.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                mainView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                mainView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                mainView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                mainView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            ])

            print("渲染完成，主视图大小: \(mainView.frame)")

            // 强制布局更新
            view.layoutIfNeeded()

            // 再次打印布局后的frame
            print("布局更新后，主视图大小: \(mainView.frame)")

            // 打印所有子视图信息
            printViewHierarchy(mainView, level: 0)

            // 测试ID功能：在渲染完成后打印所有注册的组件ID
            //            testComponentIds()
        } else {
            print("错误：未找到有效的HTML节点")
        }
    }

    /// 测试组件ID功能
    private func testComponentIds() {
        print("\n=== 测试组件ID功能 ===")

        // 获取所有注册的组件ID
        let allIds = JavaScriptBridge.shared.getAllComponentIds()
        print("所有注册的组件ID: \(allIds)")

        // 测试获取特定组件
        if let redBox = JavaScriptBridge.shared.getElementById("red-box") {
            print("找到红色区域组件: \(type(of: redBox))")
        }

        if let blueButton = JavaScriptBridge.shared.getElementById("blue-button") {
            print("找到蓝色按钮组件: \(type(of: blueButton))")
        }

        // 测试修改组件属性
        print("\n测试修改组件属性...")

        // 修改文本内容
        let success1 = JavaScriptBridge.shared.setComponentProperty(
            "red-text", property: "text", value: "修改后的红色文本")
        print("修改红色文本: \(success1 ? "成功" : "失败")")

        // 修改背景色
        let success2 = JavaScriptBridge.shared.setComponentProperty(
            "green-box", property: "background-color", value: "FF00FF")
        print("修改绿色区域背景色为紫色: \(success2 ? "成功" : "失败")")

        // 隐藏组件
        let success3 = JavaScriptBridge.shared.setComponentProperty(
            "baidu-logo", property: "hidden", value: true)
        print("隐藏百度Logo: \(success3 ? "成功" : "失败")")

        // 获取组件属性
        print("\n测试获取组件属性...")

        if let text = JavaScriptBridge.shared.getComponentProperty("blue-title", property: "text") {
            print("蓝色标题文本: \(text)")
        }

        if let bgColor = JavaScriptBridge.shared.getComponentProperty(
            "blue-box", property: "background-color")
        {
            print("蓝色区域背景色: \(bgColor)")
        }

        // 测试添加事件监听器
        print("\n测试事件监听器...")

        let success4 = JavaScriptBridge.shared.addEventListener(
            "green-box", event: "click", action: "handleGreenBoxClick")
        print("为绿色区域添加点击事件: \(success4 ? "成功" : "失败")")

        print("\n=== ID功能测试完成 ===")
    }
    private func printNodeTree(_ node: HTMLNode, level: Int) {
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

    private func printViewHierarchy(_ view: UIView, level: Int) {
        let indent = String(repeating: "  ", count: level)
        let viewType = String(describing: type(of: view))
        let frame = view.frame
        let backgroundColor = view.backgroundColor?.description ?? "nil"
        let id = view.accessibilityIdentifier ?? "无ID"

        print("\(indent)\(viewType) [id: \(id)] frame: \(frame) bg: \(backgroundColor)")

        for subview in view.subviews {
            printViewHierarchy(subview, level: level + 1)
        }
    }
}
