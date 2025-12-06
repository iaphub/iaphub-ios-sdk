//
//  UserUpdateTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class UserUpdateTests: IaphubTestCase {

   func test01_detectUserUpdate() async throws {
      var productsForSale = try await Iaphub.getProductsForSale()
      
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            return [
               "productsForSale": [],
               "activeProducts": [
                  [
                     "id": "61781dff9bf07f0c7d32c9a7",
                     "sku": "renewable_subscription",
                     "type": "renewable_subscription",
                     "purchase": "2e517bdd0613c16f11e7faz3",
                     "purchaseDate": "2021-05-22T01:34:40.462Z",
                     "platform": "ios",
                     "isFamilyShare": false,
                     "expirationDate": "2023-05-22T01:34:40.462Z",
                     "subscriptionState": "active",
                     "subscriptionPeriodType": "normal",
                     "isSubscriptionRenewable": true,
                     "isSubscriptionPaused": false
                  ]
               ]
            ]
         }
         return nil
      }
      // Force refresh
      Iaphub.shared.user?.resetCache()
      
      let activeProducts = try await Iaphub.getActiveProducts()
      productsForSale = try await Iaphub.getProductsForSale()
      XCTAssertEqual(activeProducts.count, 1)
      XCTAssertEqual(productsForSale.count, 0)
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      XCTAssertEqual(IaphubTestCase.delegate.userUpdateCount, 1)
      XCTAssertEqual(activeProducts[0].subscriptionState, "active")
      XCTAssertEqual(activeProducts[0].localizedPrice, "$9.99")
      XCTAssertEqual(activeProducts[0].expirationDate?.timeIntervalSince1970, 1684719280.462)
   }

}
