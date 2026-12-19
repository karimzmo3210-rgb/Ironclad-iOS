import XCTest
@testable import Ironclad

final class DomainRulesTests: XCTestCase {
    func testNormalization() {
        XCTAssertEqual(DomainRules.normalized("  Instagram.COM  "), "instagram.com")
        XCTAssertEqual(DomainRules.normalized("www.reddit.com"), "www.reddit.com")
        XCTAssertEqual(DomainRules.normalized("example-site.co.uk"), "example-site.co.uk")
    }
    func testRejectsNonDomainInputs() {
        for input in ["", "localhost", "https://example.com", "example.com/path",
                      "*.example.com", "example..com", "example.com:443",
                      "-bad.example.com", "bad-.example.com", "127.0.0.1",
                      "exa mple.com", "example.com.", String(repeating: "a", count: 64) + ".com"] {
            XCTAssertNil(DomainRules.normalized(input), input)
        }
    }
}
