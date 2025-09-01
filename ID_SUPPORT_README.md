# HTML 组件 ID 支持功能说明

## 功能概述

现在每个 HTML 组件都支持 `id` 属性，可以通过 JavaScript 接口获取和操作这些组件。

## 支持的组件类型

- `<view>` - UIView 容器组件
- `<text>` - UILabel 文本组件  
- `<button>` - UIButton 按钮组件
- `<image>` - UIImageView 图片组件
- `<list>` - UITableView 列表组件

## HTML 使用方式

```html
<!-- 为每个组件添加 id 属性 -->
<view id="main-container" background-color="F0F0F0">
    <text id="title-text" font-size="18">标题文本</text>
    <button id="action-button" on-click="handleClick">点击按钮</button>
    <image id="logo-image" src="logo.png" width="50" height="50"/>
    <list id="item-list">
        <text id="item-1">列表项 1</text>
        <text id="item-2">列表项 2</text>
    </list>
</view>
```

## JavaScript 接口

### 1. 获取组件

```javascript
// 根据 ID 获取组件
var component = NativeComponent.getElementById("main-container");

// 获取所有已注册的组件 ID
var allIds = NativeComponent.getAllComponentIds();
```

### 2. 设置组件属性

```javascript
// 修改文本内容
NativeComponent.setProperty("title-text", "text", "新的标题");

// 修改背景颜色
NativeComponent.setProperty("main-container", "background-color", "FF0000");

// 隐藏/显示组件
NativeComponent.setProperty("logo-image", "hidden", true);

// 修改透明度
NativeComponent.setProperty("action-button", "alpha", 0.5);
```

### 3. 获取组件属性

```javascript
// 获取文本内容
var text = NativeComponent.getProperty("title-text", "text");

// 获取背景颜色
var bgColor = NativeComponent.getProperty("main-container", "background-color");

// 获取组件框架信息
var frame = NativeComponent.getProperty("logo-image", "frame");
```

### 4. 添加事件监听器

```javascript
// 为组件添加点击事件
NativeComponent.addEventListener("action-button", "click", "handleButtonClick");
NativeComponent.addEventListener("main-container", "tap", "handleContainerTap");

// 事件处理函数
function handleButtonClick() {
    console.log("按钮被点击了！");
}

function handleContainerTap() {
    console.log("容器被点击了！");
}
```

## 支持的属性列表

### 通用属性
- `hidden` (Boolean) - 隐藏/显示
- `alpha` (Number) - 透明度 (0.0-1.0)
- `background-color` (String) - 背景颜色 (十六进制)
- `frame` (Object) - 框架信息 { x, y, width, height }

### 文本组件专用属性
- `text` (String) - 文本内容
- `text-color` (String) - 文字颜色 (十六进制)

### 按钮组件专用属性
- `text` (String) - 按钮标题
- `text-color` (String) - 按钮标题颜色

## 原生接口 (Swift)

### JavaScriptBridge 类方法

```swift
// 获取组件
let component = JavaScriptBridge.shared.getElementById("my-id")

// 获取所有组件 ID
let allIds = JavaScriptBridge.shared.getAllComponentIds()

// 设置属性
let success = JavaScriptBridge.shared.setComponentProperty("my-id", property: "text", value: "新文本")

// 获取属性
let value = JavaScriptBridge.shared.getComponentProperty("my-id", property: "text")

// 添加事件监听器
let success = JavaScriptBridge.shared.addEventListener("my-id", event: "click", action: "myFunction")
```

### HTMLViewRenderer 类方法

```swift
// 获取已注册的组件
let component = HTMLViewRenderer.getComponent(byId: "my-id")

// 获取所有组件 ID
let allIds = HTMLViewRenderer.getAllComponentIds()

// 清除组件注册表
HTMLViewRenderer.clearComponentRegistry()
```

## 实际使用示例

### 1. 动态修改界面

```javascript
function changeTheme() {
    // 修改主题颜色
    NativeComponent.setProperty("main-container", "background-color", "2C3E50");
    NativeComponent.setProperty("title-text", "text-color", "FFFFFF");
    NativeComponent.setProperty("action-button", "background-color", "3498DB");
}
```

### 2. 交互式动画

```javascript
function animateButton() {
    // 淡出
    NativeComponent.setProperty("action-button", "alpha", 0.3);
    
    setTimeout(function() {
        // 淡入并改变颜色
        NativeComponent.setProperty("action-button", "alpha", 1.0);
        NativeComponent.setProperty("action-button", "background-color", "E74C3C");
    }, 500);
}
```

### 3. 批量操作

```javascript
function updateList() {
    var items = ["item-1", "item-2", "item-3"];
    
    items.forEach(function(itemId, index) {
        NativeComponent.setProperty(itemId, "text", "更新的项目 " + (index + 1));
    });
}
```

## 注意事项

1. **ID 唯一性**: 每个组件的 ID 应该是唯一的
2. **属性类型**: 设置属性时要注意数据类型匹配
3. **事件处理**: JavaScript 函数名作为字符串传递给原生代码
4. **内存管理**: 组件注册表会自动管理组件引用
5. **错误处理**: 不存在的 ID 或属性会返回 nil/false

## 调试技巧

1. 使用 `getAllComponentIds()` 查看所有可用组件
2. 检查控制台输出了解组件注册情况
3. 使用 `getProperty()` 验证属性设置是否成功
4. 在 Xcode 控制台查看详细的错误信息

## 扩展功能

可以根据需要扩展更多属性和事件类型：

1. 添加更多 CSS 样式属性支持
2. 支持动画属性
3. 添加更多事件类型 (长按、双击等)
4. 支持自定义组件类型

这个 ID 支持功能为 HTML 解析器提供了强大的动态交互能力，使得可以通过 JavaScript 完全控制 iOS 原生界面组件。