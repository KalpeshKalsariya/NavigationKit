//
//  DeepLink.swift
//  NavigationKit
//
//  A small, framework-neutral value that breaks a URL into the parts an app
//  needs to decide where to navigate. It carries no UIKit types, so it can be
//  parsed and unit tested on any platform.
//

import Foundation

/// A parsed representation of an incoming URL, such as
/// `myapp://product/42?ref=email` or `https://myapp.com/product/42`.
public struct DeepLink: Equatable {

    /// The original URL that was opened.
    public let url: URL

    /// The URL scheme, for example `myapp` or `https`.
    public let scheme: String?

    /// The host part, for example `product` in `myapp://product/42`.
    public let host: String?

    /// Path pieces with empty segments removed. For `myapp://product/42/reviews`
    /// this is `["product", "42", "reviews"]`. For a web URL the host is not a
    /// path piece, so `https://myapp.com/product/42` gives `["product", "42"]`.
    public let pathComponents: [String]

    /// Query values keyed by name. For `?ref=email&id=9` this is
    /// `["ref": "email", "id": "9"]`.
    public let queryItems: [String: String]

    /// Builds a deep link from a URL. Returns `nil` when the URL cannot be read.
    ///
    /// - Parameter url: The URL to parse.
    public init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return nil
        }

        self.url = url
        self.scheme = components.scheme
        self.host = components.host

        self.pathComponents = components.path
            .split(separator: "/")
            .map(String.init)

        var items: [String: String] = [:]
        for item in components.queryItems ?? [] {
            items[item.name] = item.value
        }
        self.queryItems = items
    }

    /// Builds a deep link from a string. Returns `nil` when the string is not a
    /// valid URL.
    ///
    /// - Parameter string: The URL text, for example `"myapp://home"`.
    public init?(string: String) {
        guard let url = URL(string: string) else { return nil }
        self.init(url: url)
    }
}

// MARK: - Convenience lookups

public extension DeepLink {

    /// The path piece at an index, or `nil` when the index is out of range.
    ///
    /// - Parameter index: The zero-based position in `pathComponents`.
    func pathComponent(at index: Int) -> String? {
        guard index >= 0, index < pathComponents.count else { return nil }
        return pathComponents[index]
    }

    /// The value of a query item by name, or `nil` when it is missing.
    ///
    /// - Parameter name: The query item key.
    func queryValue(_ name: String) -> String? {
        queryItems[name]
    }
}
