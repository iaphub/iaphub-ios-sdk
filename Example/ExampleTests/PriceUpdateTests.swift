//
//  PriceUpdateTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
import StoreKitTest
@testable import Iaphub

@available(iOS 14.0, *)
class PriceUpdateTests: IaphubTestCase {
   
   func test_reproduce_price_update_issue() async throws {
      let date1 = Date()
      var products = try await Iaphub.getProductsForSale()
      let product = products.first(where: { $0.sku == "renewable_subscription" })
      XCTAssertNotNil(product)
      XCTAssertEqual(product?.price, 9.99)
      XCTAssertEqual(Iaphub.shared.testing.lastApiRequest?.url?.absoluteString.contains("/user"), true)
      XCTAssertEqual(Iaphub.shared.testing.lastApiRequest?.statusCode, 200)
      XCTAssertGreaterThan(Iaphub.shared.testing.lastApiRequestDate!, date1)
      
      // Simulate a "Stale" Cache / Price Change
      // We manually modify the cached product's price to $4.99.
      // This simulates a scenario where the object in memory has an old price,
      // and we want to verify if the next fetch updates it to the "current" StoreKit price ($9.99).
      if let user = Iaphub.shared.user, let product = user.productsForSale.first(where: { $0.sku == "renewable_subscription" }) {
         product.price = 4.99
         product.localizedPrice = "$4.99"
      }
      
      // Reset the fetchDate to force the SDK to refresh the products
      Iaphub.shared.user?.resetCache()
      
      // Refresh
      let date2 = Date()
      products = try await Iaphub.getProductsForSale()
      XCTAssertEqual(Iaphub.shared.testing.lastApiRequest?.url?.absoluteString.contains("/user"), true)
      XCTAssertEqual(Iaphub.shared.testing.lastApiRequest?.statusCode, 304)
      XCTAssertGreaterThan(Iaphub.shared.testing.lastApiRequestDate!, date2)
      
      // Check the price has been updated
      let productUpdated = products.first(where: { $0.sku == "renewable_subscription" })
      XCTAssertNotNil(productUpdated)
      XCTAssertEqual(productUpdated?.price, 9.99)
      XCTAssertEqual(productUpdated?.localizedPrice, "$9.99")
   }

}
