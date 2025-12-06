//
//  BillingUnavailableTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class BillingUnavailableTests: IaphubTestCase {

   func test01_billingUnavailable() async throws {
      Iaphub.shared.testing.billingUnavailable = true
      let products = try await Iaphub.getProductsForSale()
      XCTAssertEqual(products.count, 0)
      let status = Iaphub.getBillingStatus()
      XCTAssertEqual(status.filteredProductIds, ["consumable", "renewable_subscription"])
      XCTAssertEqual(status.error?.code, "billing_unavailable")
   }

}
