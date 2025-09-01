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

        // 示例HTML代码 - 更复杂的层级结构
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

                <image id="baidu-logo" background-color="FFFF00"  src="https://www.baidu.com/img/flexible/logo/pc/result@2.png"  width="30" height="30" top="300" left="20"> </image>
                
                <list id="demo-list" left="20" top="350" width="310" height="200" background-color="FFFFFF">
                    <view id="list-item-1" background-color="F0F0F0" width="300" height="100">
                        <text id="item1-title" left="10" top="10" text-color="333333" font-size="16">第一个项目</text>
                        <text id="item1-desc" left="10" top="35" text-color="666666" font-size="12">这是一个带样式的列表项</text>
                    </view>
                    <view id="list-item-2" background-color="E8F5E8" width="300" height="50">
                        <text id="item2-text" left="10" top="15" text-color="006600" font-size="14">绿色背景的项目</text>
                    </view>
                    <view id="list-item-3" background-color="FFE8E8" width="300" height="70">
                        <text id="item3-title" left="10" top="10" text-color="CC0000" font-size="16">红色主题</text>
                        <button id="item3-button" left="200" top="20" background-color="CC0000" text-color="FFFFFF" width="80" height="30">按钮</button>
                    </view>
                    <text id="simple-text" text-color="0066CC" font-size="14">简单文本项目</text>
                    <view id="list-item-4" background-color="F5F5DC" width="300" height="80">
                        <text id="item4-title" left="10" top="10" text-color="8B4513" font-size="15">最后一个复杂项目</text>
                        <text id="item4-desc1" left="10" top="35" text-color="666666" font-size="12">包含多行文本和不同颜色</text>
                        <text id="item4-desc2" left="10" top="55" text-color="FF6600" font-size="11">支持自定义样式和布局</text>
                    </view>
                </list>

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

            print("渲染完成，主视图大小: \(mainView.frame)")

            // 测试ID功能：在渲染完成后打印所有注册的组件ID
            testComponentIds()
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
}
