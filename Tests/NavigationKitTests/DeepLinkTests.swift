//
//  DeepLinkTests.swift
//  NavigationKitTests
//
//  Pure parsing tests. No UIKit, so they run on any platform.
//

import XCTest
@testable import NavigationKit

final class DeepLinkTests: XCTestCase {

    func testCustomSchemeWithHostAndPath() throws {
        let link = try XCTUnwrap(DeepLink(string: "myapp://product/42/reviews"))

        XCTAssertEqual(link.scheme, "myapp")
        XCTAssertEqual(link.host, "product")
        XCTAssertEqual(link.pathComponents, ["42", "reviews"])
    }

    func testQueryItemsAreParsed() throws {
        let link = try XCTUnwrap(DeepLink(string: "myapp://cart?ref=email&id=9"))

        XCTAssertEqual(link.host, "cart")
        XCTAssertEqual(link.queryValue("ref"), "email")
        XCTAssertEqual(link.queryValue("id"), "9")
        XCTAssertNil(link.queryValue("missing"))
    }

    func testWebURLPathComponents() throws {
        let link = try XCTUnwrap(DeepLink(string: "https://myapp.com/product/42"))

        XCTAssertEqual(link.scheme, "https")
        XCTAssertEqual(link.host, "myapp.com")
        XCTAssertEqual(link.pathComponents, ["product", "42"])
    }

    func testPathComponentAtIndex() throws {
        let link = try XCTUnwrap(DeepLink(string: "myapp://product/42"))

        XCTAssertEqual(link.pathComponent(at: 0), "42")
        XCTAssertNil(link.pathComponent(at: 5))
        XCTAssertNil(link.pathComponent(at: -1))
    }

    func testEmptyPathGivesNoComponents() throws {
        let link = try XCTUnwrap(DeepLink(string: "myapp://home"))

        XCTAssertEqual(link.host, "home")
        XCTAssertTrue(link.pathComponents.isEmpty)
    }
}
