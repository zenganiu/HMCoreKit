# HMCoreKit-基础核心库
[![License](https://img.shields.io/github/license/mashape/apistatus.svg)](https://gitee.com/HuiMin18/HMCoreKit)
## **基础UI组件**
本项目是基础UI组件
## Cocoapod 使用
``` Ruby
pod 'HMCoreKit',:git=>'https://gitee.com/HuiMin18/HMCoreKit.git'
或者
source 'https://gitee.com/HuiMin18/HMCoreKit.git'
pod 'HMBaseUIKit'
```

## Swift Package Manager 使用
Xcode 中选择 **File → Add Package Dependencies...**，输入仓库地址：

```
https://gitee.com/HuiMin18/HMCoreKit.git
```

选择版本规则（Up to Next Major，起始 `0.0.3`）或指定 tag/branch 即可。

也可以在宿主工程的 `Package.swift` 中声明依赖：

``` Swift
dependencies: [
    .package(url: "https://gitee.com/HuiMin18/HMCoreKit.git", from: "0.0.3")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: ["HMCoreKit"]
    )
]
```

要求：iOS 15.0+，Swift 5。

## 版本变更记录
| 版本 | 内容 | 日期 |
| ---- |  ---- |  ---- | 
| 0.0.1 | 第一个版本 | 2021-01-27 |
| 0.0.2 | 新增appstore判断 | 2026-06-12 |



