# HTML解析器 iOS 实现

这是一个将HTML标签解析并转换为iOS原生组件的简单实现。

## 功能特点

- 支持解析并渲染以下HTML标签：
  - `<view>` -> `UIView`
  - `<text>` -> `UILabel`
  - `<button>` -> `UIButton`
  - `<image>` -> `UIImageView`
  - `<list>` -> `UITableView`
- 支持基本的属性解析，如颜色、大小、对齐方式等
- 使用Auto Layout自动布局组件

## 项目结构

- `HTMLNode.swift` - 定义HTML节点的数据结构
- `HTMLParser.swift` - 实现HTML字符串解析逻辑
- `HTMLViewRenderer.swift` - 实现HTML节点到iOS组件的转换
- `UIColor+Hex.swift` - 扩展UIColor支持从十六进制字符串创建颜色
- `ViewController.swift` - 示例代码，展示如何使用解析器

## 通过Swift Package Manager添加SnapKit依赖

虽然当前项目使用原生Auto Layout实现，但您可以按照以下步骤添加SnapKit依赖，并使用更简洁的约束语法：

1. 在Xcode中打开项目
2. 点击菜单 `File` > `Add Packages...`
3. 在搜索框中输入 `https://github.com/SnapKit/SnapKit.git`
4. 点击 `Add Package` 按钮
5. 在弹出的对话框中，确保您的项目被选中，然后点击 `Add Package`

## 使用SnapKit的代码示例

添加SnapKit依赖后，您可以修改 `ViewController.swift` 文件，使用更简洁的约束语法：

```swift
import UIKit
import SnapKit

class ViewController: UIViewController {
    // ...
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置背景色
        view.backgroundColor = UIColor.white
        
        // 示例HTML代码
        let htmlString = """
        <view background-color="F0F0F0" width="300" height="500">
            <text font-size="24" text-color="0000FF" text-align="center">HTML解析器测试</text>
            
            <view background-color="FFFFFF" width="280" height="100" style="margin-top: 20;">
                <text font-size="16" text-color="333333">这是一段文本内容，测试text标签的解析效果。</text>
            </view>
            
            <button background-color="00FF00" text-color="000000" font-size="18" width="200" height="44" on-click="button_action">点击按钮</button>
            
            <image src="https://via.placeholder.com/150" width="150" height="150" style="margin-top: 20;"></image>
            
            <list width="280" height="150" style="margin-top: 20;">
                <text font-size="16">列表项 1</text>
                <text font-size="16">列表项 2</text>
                <text font-size="16">列表项 3</text>
                <text font-size="16">列表项 4</text>
                <text font-size="16">列表项 5</text>
            </list>
        </view>
        """
        
        // 解析HTML
        let rootNode = HTMLParser.parse(htmlString)
        
        // 渲染所有子组件
        if !rootNode.children.isEmpty {
            // 创建一个容器视图来放置所有子组件
            let containerView = UIView()
            containerView.backgroundColor = UIColor.clear
            view.addSubview(containerView)
            
            // 使用SnapKit设置容器视图的约束
            containerView.snp.makeConstraints {
                $0.center.equalTo(view)
                $0.width.lessThanOrEqualTo(view).offset(-40)
                $0.height.lessThanOrEqualTo(view).offset(-40)
            }
            
            // 用于垂直布局的约束
            var lastView: UIView? = nil
            
            // 遍历所有子节点并渲染
            for childNode in rootNode.children {
                let renderedView = HTMLViewRenderer.renderNode(childNode)
                containerView.addSubview(renderedView)
                
                // 使用SnapKit设置约束
                renderedView.snp.makeConstraints {
                    // 设置宽度约束
                    if renderedView.frame.width > 0 {
                        $0.width.equalTo(renderedView.frame.width)
                    } else {
                        $0.width.equalTo(containerView).offset(-20)
                    }
                    
                    // 设置水平居中
                    $0.centerX.equalTo(containerView)
                    
                    // 设置垂直布局
                    if lastView == nil {
                        // 第一个视图，距离容器顶部有间距
                        $0.top.equalTo(containerView).offset(20)
                    } else {
                        // 不是第一个视图，距离上一个视图有间距
                        $0.top.equalTo(lastView!.snp.bottom).offset(20)
                    }
                }
                
                lastView = renderedView
            }
            
            // 如果有子视图，设置最后一个视图与容器底部的间距
            if let lastView = lastView {
                lastView.snp.makeConstraints {
                    $0.bottom.equalTo(containerView).offset(-20)
                }
            }
        }
    }
}
```

## 使用说明

1. 在 `ViewController.swift` 文件中，您可以修改示例HTML代码来测试不同的标签和属性组合
2. 每个标签支持的属性在相应的渲染方法中定义
3. 可以扩展 `HTMLParser.swift` 和 `HTMLViewRenderer.swift` 文件来支持更多的HTML标签和属性

## 注意事项

- 这是一个简化的HTML解析器，实际应用中可能需要更复杂的解析逻辑
- 图片加载使用了同步方式，实际应用中应使用异步加载
- 列表的实现比较简单，实际应用中可能需要更复杂的数据源和代理实现