import XCTest
@_spi(SynqtAddon) @testable import SynqtCore

final class SynqtCoreTests: XCTestCase {

    private func payin(_ id: String = "order-1") throws -> Payin {
        try Synqt(.sandbox).payin(token: "a.b+c", payinID: id, money: Money(amount: Decimal(string: "12.30")!, currencyCode: "ZAR"),
                                  returnURL: "https://x.io/return", callbackURL: "https://x.io/cb")
    }

    func testPaymentAppUrlEncodesParams() throws {
        XCTAssertEqual(
            "https://payment.sandbox.synqt.io/?merchantCode=MID&idPayin=order-1&token=a.b%2Bc&amount=12.3" +
                "&currencyCode=ZAR&callbackUrl=https%3A%2F%2Fx.io%2Fcb&returnUrl=https%3A%2F%2Fx.io%2Freturn&emailAddress=a%40b.co",
            try payin().paymentAppURL(merchantCode: "MID", extra: ["emailAddress": "a@b.co"])
        )
    }

    func testPaymentAppOffersAMethodAndEditablePrefill() throws {
        let url = try payin().paymentAppURL(merchantCode: "MID", paymentMethodCode: "CAPITEC_PAY", prefill: ["phoneNumber": "+27821234567"])
        XCTAssertTrue(url.hasSuffix("&paymentMethodCode=CAPITEC_PAY&optionsAvailable=true&phoneNumber=%2B27821234567&allowCustomerDataChange=true"), url)
        XCTAssertFalse(try payin().paymentAppURL(merchantCode: "MID").contains("optionsAvailable"))
    }

    func testRejectsUnsafeId() {
        XCTAssertThrowsError(try payin("../x"))
    }

    func testReturnURLMustBeHttps() {
        let money = Money(amount: 1, currencyCode: "ZAR")
        for bad in ["http://x.io/return", "myapp://return", "x.io/return"] {
            XCTAssertThrowsError(try Synqt(.sandbox).payin(token: "t", payinID: "o-1", money: money, returnURL: bad, callbackURL: "https://x.io/cb"), bad)
        }
    }

    func testParsesRedirect() throws {
        XCTAssertEqual(.redirect(httpMethod: "POST", url: "https://p.io", formData: ["k": "v", "n": "1"]),
                       try parseCreatePayin(Data(#"{"redirectTo":{"method":"POST","url":"https://p.io","data":"{\"k\":\"v\",\"n\":1}"}}"#.utf8)))
    }

    func testParsesStatus() throws {
        let payinStatus = parsePayinStatus(try JSON.parse(Data(#"""
            {"paymentRequested":{"money":{"amount":100.50,"currencyCode":"ZAR"}},"fee":{"amount":2,"currencyCode":"ZAR"},
               "process":{"status":"FAILED","isTest":true,"createdAt":"2026-10-26T10:00:00Z",
                 "failureReasons":{"failureReasonCode":"ENTITY_EXPIRED","message":"Expired","failedAt":"2026-10-26T12:00:00Z"}},
               "paymentMethodResponse":{"paymentMethodCode":"CAPITEC_PAY"}}
            """#.utf8)))
        XCTAssertEqual(.failed, payinStatus.status)
        XCTAssertTrue(payinStatus.status.isFinal && payinStatus.isTest)
        XCTAssertEqual(Money(amount: Decimal(string: "100.5")!, currencyCode: "ZAR"), payinStatus.requested)
        XCTAssertEqual("ENTITY_EXPIRED", payinStatus.failureReason?.code)
        guard case .capitecPay = payinStatus.paymentMethod else { return XCTFail() }
    }

    func testUnknownStatusIsNotFinal() throws {
        let payinStatus = parsePayinStatus(try JSON.parse(Data(#"{"process":{"status":"ON_HOLD"}}"#.utf8)))
        XCTAssertEqual(.unknown, payinStatus.status)
        XCTAssertFalse(payinStatus.status.isFinal)
    }

    func testRandUsesTheHouseFormat() {
        XCTAssertEqual("R1,250.00", formatMoney(1250, "ZAR"))
        XCTAssertEqual("USD 1,250.50", formatMoney(Decimal(string: "1250.5")!, "USD"))
        XCTAssertEqual("BTC 0.00012345", formatMoney(Decimal(string: "0.00012345")!, "BTC")) // real decimals are never rounded away
    }
}
