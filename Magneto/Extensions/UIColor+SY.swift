//
//  UIColor+SY.swift
//  Magneto
//
//  Created by Stanislas Chevallier on 03/12/2018.
//  Copyright © 2018 Syan.
//

import UIKit

extension UIColor {
    convenience init(light: UIColor, dark: UIColor) {
        self.init(dynamicProvider: { $0.userInterfaceStyle == .dark ? dark : light })
    }

    static var tint: UIColor {
        let light = UIColor(red: 64 / 255, green: 146 / 255, blue: 247 / 255, alpha: 1)
        let dark  = UIColor(red:  0 / 255, green: 106 / 255, blue: 230 / 255, alpha: 1)
        return UIColor(light: light, dark: dark)
    }

    static var darkTint: UIColor {
        return UIColor(red: 22, green: 59, blue: 190).withAlphaComponent(0.5)
    }

    static var tintOnBackground: UIColor {
        return UIColor(light: tint, dark: tint.lighter()!)
    }

    static var background: UIColor {
        return .systemGroupedBackground
    }

    static var backgroundAlt: UIColor {
        return .secondarySystemGroupedBackground
    }

    static var cellBackground: UIColor {
        if UIDevice.isCatalyst {
            return .background
        }
        return .secondarySystemGroupedBackground
    }

    static var cellBackgroundAlt: UIColor {
        if UIDevice.isCatalyst {
            return .background
        }
        return cellBackground.withAlphaComponent(0.90)
    }

    static var splitSeparator: UIColor {
        if UIDevice.isCatalyst {
            return UIColor.black
        } else {
            return UIColor.opaqueSeparator
        }
    }

    static var normalText: UIColor {
        return UIColor.label
    }

    static var normalTextOnTint: UIColor {
        return .white
    }

    static var altText: UIColor {
        return UIColor.secondaryLabel
    }

    static var altTextOnTint: UIColor {
        return UIColor.lightGray
    }

    static var disabledText: UIColor {
        return UIColor.placeholderText
    }

    static var seeder: UIColor {
        return UIColor(red: 0.39, green: 0.79, blue: 0.34, alpha: 1)
    }

    static var leechers: UIColor {
        return .systemRed
    }

    static var fieldBackground: UIColor {
        return background.withAlphaComponent(0.6)
    }
}
