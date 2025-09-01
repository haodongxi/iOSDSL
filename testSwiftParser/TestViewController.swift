import UIKit

class TestViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置背景色以便于观察
        view.backgroundColor = UIColor.white
        
        // 示例HTML代码
        let htmlString = """
        <view background-color="F0F0F0" width="375" height="812">
                <view left="50" top="50" background-color="FF0000" width="50" height="50">
                </view>
        </view>
        """
        
        // 解析HTML
        let rootNode = HTMLParser.parse(htmlString)
        
        // 打印解析结果用于调试
        print("\n=== TestViewController - 解析结果 ===")
        printNodeDetails(node: rootNode, indent: 0)
        
        // 渲染最外层的view节点
        if let firstChild = rootNode.children.first {
            // 渲染最外层的视图节点
            let mainView = HTMLViewRenderer.renderNode(firstChild)
            
            // 打印视图信息
            print("\n=== TestViewController - 渲染结果 ===")
            print("主视图类型: \(type(of: mainView))")
            print("主视图框架: \(mainView.frame)")
            print("子视图数量: \(mainView.subviews.count)")
            
            // 如果有子视图，打印子视图信息
            if let subView = mainView.subviews.first {
                print("子视图类型: \(type(of: subView))")
                print("子视图框架: \(subView.frame)")
                print("子视图背景色: \(String(describing: subView.backgroundColor))")
            }
            
            // 确保使用自动布局
            mainView.translatesAutoresizingMaskIntoConstraints = false
            
            // 添加到当前视图
            view.addSubview(mainView)
            
            // 居中显示主视图
            mainView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
            mainView.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
            
            // 确认子视图约束已激活
            if let subView = mainView.subviews.first {
                print("\n=== TestViewController - 子视图约束 ===")
                for constraint in mainView.constraints {
                    if constraint.firstItem === subView || constraint.secondItem === subView {
                        print("约束: \(constraint) - 激活状态: \(constraint.isActive)")
                    }
                }
            }
        }
    }
    
    // 递归打印节点详情
    private func printNodeDetails(node: HTMLNode, indent: Int) {
        let indentStr = String(repeating: "  ", count: indent)
        
        if node.tagName == "text" {
            if let textContent = node.textContent, !textContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                print("\(indentStr)文本节点: '\(textContent)'\n\(indentStr) 属性: \(node.attributes)")
            }
        } else {
            print("\(indentStr)元素节点: \(node.tagName)")
            print("\(indentStr) 属性: \(node.attributes)")
            print("\(indentStr) 子节点数量: \(node.children.count)")
        }
        
        for child in node.children {
            printNodeDetails(node: child, indent: indent + 1)
        }
    }
}

@main
struct TestApp {
    static func main() {
        // 创建并显示测试视图控制器
        let window = UIWindow(frame: UIScreen.main.bounds)
        let viewController = TestViewController()
        window.rootViewController = viewController
        window.makeKeyAndVisible()
        
        // 保持应用程序运行
        RunLoop.main.run()
    }
}