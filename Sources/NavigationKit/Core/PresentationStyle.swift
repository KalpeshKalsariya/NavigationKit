//
//  PresentationStyle.swift
//  NavigationKit
//
//  Defines how a modally presented route should appear on screen.
//

import Foundation

/// The way a route is shown when it is presented modally (not pushed).
///
/// Use this with `Router.present(_:style:...)`. Push navigation does not use
/// this type because a push always slides in from the trailing edge inside the
/// current navigation stack.
public enum PresentationStyle: Equatable {

    /// A standard sheet. On iOS 14 and iOS 15 this behaves like a page sheet.
    /// On iOS 15 and later the system may show it as a resizable sheet.
    case sheet

    /// A modal that covers the whole screen. The user cannot swipe it away, so
    /// the presented flow must give the user a way to dismiss it.
    case fullScreen

    /// A modal that keeps the current context partly visible behind it. This is
    /// useful for pop-ups such as alerts styled as custom views.
    case overCurrentContext
}
