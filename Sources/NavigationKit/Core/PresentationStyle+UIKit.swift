//
//  PresentationStyle+UIKit.swift
//  NavigationKit
//
//  Maps the framework-neutral PresentationStyle to a UIKit presentation style.
//  Kept in a UIKit-guarded file so the enum itself stays platform independent.
//

#if canImport(UIKit)
import UIKit

extension PresentationStyle {

    /// The matching UIKit modal presentation style.
    var modalPresentationStyle: UIModalPresentationStyle {
        switch self {
        case .sheet:
            // `.automatic` becomes a resizable sheet on iOS 15+ and a page sheet
            // on iOS 14, which is the closest built-in match on the lower floor.
            return .automatic
        case .fullScreen:
            return .fullScreen
        case .overCurrentContext:
            return .overFullScreen
        }
    }
}
#endif
