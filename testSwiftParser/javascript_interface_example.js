// JavaScript 接口示例
// 这个文件展示了如何通过 JavaScript 与 iOS 原生组件进行交互

// 模拟 JavaScript 环境中的接口函数
var NativeComponent = {
    
    // 根据ID获取组件
    getElementById: function(id) {
        // 这个函数会调用原生的 JavaScriptBridge.shared.getElementById(id)
        // 实际实现需要通过 WebView 的 JavaScript Bridge 或 WKScriptMessageHandler
        console.log("获取组件: " + id);
        return { id: id, type: "native_component" };
    },
    
    // 获取所有组件ID
    getAllComponentIds: function() {
        // 调用原生的 JavaScriptBridge.shared.getAllComponentIds()
        console.log("获取所有组件ID");
        return ["main-container", "red-box", "green-box", "blue-box"];
    },
    
    // 设置组件属性
    setProperty: function(id, property, value) {
        // 调用原生的 JavaScriptBridge.shared.setComponentProperty(id, property, value)
        console.log("设置组件属性: " + id + "." + property + " = " + value);
        return true;
    },
    
    // 获取组件属性
    getProperty: function(id, property) {
        // 调用原生的 JavaScriptBridge.shared.getComponentProperty(id, property)
        console.log("获取组件属性: " + id + "." + property);
        return "mock_value";
    },
    
    // 添加事件监听器
    addEventListener: function(id, event, callback) {
        // 调用原生的 JavaScriptBridge.shared.addEventListener(id, event, callback)
        console.log("添加事件监听器: " + id + "." + event + " -> " + callback);
        return true;
    }
};

// 使用示例
function testNativeComponents() {
    console.log("=== JavaScript 原生组件交互测试 ===");
    
    // 获取所有组件ID
    var allIds = NativeComponent.getAllComponentIds();
    console.log("所有组件ID:", allIds);
    
    // 获取特定组件
    var redBox = NativeComponent.getElementById("red-box");
    console.log("红色区域组件:", redBox);
    
    // 修改组件属性
    NativeComponent.setProperty("red-text", "text", "JavaScript修改的文本");
    NativeComponent.setProperty("green-box", "background-color", "FF00FF");
    NativeComponent.setProperty("baidu-logo", "hidden", true);
    
    // 获取组件属性
    var text = NativeComponent.getProperty("blue-title", "text");
    var bgColor = NativeComponent.getProperty("blue-box", "background-color");
    console.log("蓝色标题文本:", text);
    console.log("蓝色区域背景色:", bgColor);
    
    // 添加事件监听器
    NativeComponent.addEventListener("green-box", "click", "handleGreenBoxClick");
    NativeComponent.addEventListener("blue-button", "click", "handleBlueButtonClick");
}

// 事件处理函数
function handleGreenBoxClick() {
    console.log("绿色区域被点击了！");
    // 修改绿色区域的颜色
    NativeComponent.setProperty("green-box", "background-color", "FFFF00");
}

function handleBlueButtonClick() {
    console.log("蓝色按钮被点击了！");
    // 修改按钮文本
    NativeComponent.setProperty("blue-button", "text", "已点击");
}

// 动态修改界面示例
function animateComponents() {
    console.log("开始组件动画...");
    
    // 改变多个组件的样式
    setTimeout(function() {
        NativeComponent.setProperty("red-box", "background-color", "00FF00");
        NativeComponent.setProperty("red-text", "text", "现在是绿色");
    }, 1000);
    
    setTimeout(function() {
        NativeComponent.setProperty("green-box", "background-color", "0000FF");
        NativeComponent.setProperty("green-text", "text", "现在是蓝色");
    }, 2000);
    
    setTimeout(function() {
        NativeComponent.setProperty("blue-box", "background-color", "FF0000");
        NativeComponent.setProperty("blue-title", "text", "现在是红色大区域");
    }, 3000);
}

// 批量操作示例
function batchOperations() {
    console.log("执行批量操作...");
    
    var operations = [
        { id: "item1-title", property: "text", value: "JavaScript修改的标题1" },
        { id: "item2-text", property: "text", value: "JavaScript修改的标题2" },
        { id: "item3-title", property: "text", value: "JavaScript修改的标题3" },
        { id: "simple-text", property: "text", value: "JavaScript修改的简单文本" }
    ];
    
    operations.forEach(function(op) {
        NativeComponent.setProperty(op.id, op.property, op.value);
    });
}

// 运行测试
testNativeComponents();

console.log("JavaScript 接口示例加载完成！");
console.log("可以调用以下函数进行测试:");
console.log("- testNativeComponents(): 基础功能测试");
console.log("- animateComponents(): 动画效果测试");
console.log("- batchOperations(): 批量操作测试");