//
//  ProductsForSaleTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class ProductsForSaleTests: IaphubTestCase {

   func test01_getProductsForSale() async throws {
      var userFetched = false

      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            userFetched = true
         }
         return nil
      }

      let products = try await Iaphub.getProductsForSale()
      let status = Iaphub.getBillingStatus()

      XCTAssertEqual(status.filteredProductIds.count, 0)
      XCTAssertEqual(status.error, nil)

      XCTAssertEqual(products.count, 2)
      XCTAssertEqual(products[0].sku, "consumable")
      XCTAssertEqual(products[0].type, "consumable")
      XCTAssertEqual(products[0].localizedTitle, "Consumable")
      XCTAssertEqual(products[0].localizedDescription, "This is a consumable")
      XCTAssertEqual(products[0].localizedPrice, "$1.99")
      XCTAssertEqual(products[0].price, 1.99)
      XCTAssertEqual(products[0].currency, "USD")
      XCTAssertEqual(products[1].sku, "renewable_subscription")
      XCTAssertEqual(products[1].type, "renewable_subscription")
      XCTAssertEqual(products[1].localizedTitle, "Renewable subscription")
      XCTAssertEqual(products[1].localizedDescription, "This is a renewable subscription")
      XCTAssertEqual(products[1].localizedPrice, "$9.99")
      XCTAssertEqual(products[1].price, 9.99)
      XCTAssertEqual(products[1].currency, "USD")
      XCTAssertEqual(products[1].subscriptionDuration, "P1M")
      XCTAssertEqual(userFetched, true)
   }

   func test02_concurrentFetch() throws {
      IHUtil.deleteFromKeychain(key: "iaphub_user_a_61718bfd9bf07f0c7d2357d1")
      IHUtil.deleteFromKeychain(key: "iaphub_user_61718bfd9bf07f0c7d2357d1")
      
      var count = 0
      let expectation = self.expectation(description: "Concurrent fetch")
      
      func callback(err: IHError?, products: [IHProduct]?) {
         if (err == nil) {
            count += 1
         }
         if (count == 6) {
            expectation.fulfill()
         }
      }
      
      Iaphub.getProductsForSale(callback)
      Iaphub.getProductsForSale(callback)
      Iaphub.getProductsForSale(callback)
      Iaphub.getProductsForSale(callback)
      Iaphub.getProductsForSale(callback)
      Iaphub.getProductsForSale(callback)
      waitForExpectations(timeout: 5, handler: nil)
      XCTAssertEqual(count, 6)
   }

}
