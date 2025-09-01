//
//  UIColor+Hex.swift
//  testSwiftParser
//
//  Created by 郝东生 on 2025/9/1.
//

import UIKit

/// UIColor的扩展，支持从十六进制字符串创建颜色
extension UIColor {
    /// 从十六进制字符串创建颜色
    /// - Parameter hex: 十六进制颜色字符串，支持 #RRGGBB、RRGGBB、#RGB、RGB 格式
    convenience init(hex: String) {
        var hexString = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexString = hexString.replacingOccurrences(of: "#", with: "")

        var rgbValue: UInt64 = 0
        Scanner(string: hexString).scanHexInt64(&rgbValue)

        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat
        let alpha: CGFloat = 1.0

        if hexString.count == 3 {
            // RGB格式 (如: #FFF)
            red = CGFloat((rgbValue & 0xF00) >> 8) / 15.0
            green = CGFloat((rgbValue & 0x0F0) >> 4) / 15.0
            blue = CGFloat(rgbValue & 0x00F) / 15.0
        } else if hexString.count == 6 {
            // RRGGBB格式 (如: #FFFFFF)
            red = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
            green = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
            blue = CGFloat(rgbValue & 0x0000FF) / 255.0
        } else {
            // 默认返回黑色
            red = 0.0
            green = 0.0
            blue = 0.0
        }

        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }

    /// 将UIColor转换为十六进制字符串
    var hexString: String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0

        getRed(&r, green: &g, blue: &b, alpha: &a)

        let rgb: Int = (Int)(r * 255) << 16 | (Int)(g * 255) << 8 | (Int)(b * 255) << 0

        return String(format: "%06X", rgb)
    }
}
