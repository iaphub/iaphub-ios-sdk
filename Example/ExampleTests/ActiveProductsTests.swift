//
//  ActiveProductsTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class ActiveProductsTests: IaphubTestCase {

   func test01_getActiveProducts() async throws {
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
                     "isPromo": false,
                     "originalPurchase": "2e517bdd0613c16f11e7fab2",
                     "expirationDate": "2023-05-22T01:34:40.462Z",
                     "subscriptionState": "retry_period",
                     "subscriptionPeriodType": "normal",
                     "isSubscriptionRenewable": true,
                     "isSubscriptionPaused": false,
                     "price": 11.99,
                     "currency": "USD",
                     "localizedPrice": "$11.99"
                  ],
                  [
                     "id": "61781dff9bf07f0c7d32c9a8",
                     "sku": "unknown_subscription",
                     "type": "renewable_subscription",
                     "purchase": "2e517bdd0613c16f11e7faz4",
                     "purchaseDate": "2021-05-22T01:34:40.462Z",
                     "platform": "ios",
                     "isFamilyShare": false,
                     "isPromo": false,
                     "originalPurchase": "2e517bdd0613c16f21e5fab1",
                     "expirationDate": "2023-05-22T01:34:40.462Z",
                     "subscriptionState": "grace_period",
                     "subscriptionPeriodType": "normal",
                     "isSubscriptionRenewable": true,
                     "isSubscriptionPaused": false
                  ],
                  [
                     "id": "21781dff9bf02f0c6d32c5a8",
                     "type": "renewable_subscription",
                     "purchase": "6e517bdd0313c56f11e7faz9",
                     "purchaseDate": "2021-04-22T01:34:40.462Z",
                     "platform": "android",
                     "isFamilyShare": false,
                     "isPromo": true,
                     "promoCode": "SPRING",
                     "originalPurchase": "6e517bdd0313c56f11e7faz9",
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
      XCTAssertEqual(activeProducts.count, 2)
      XCTAssertEqual(activeProducts[0].sku, "unknown_subscription")
      XCTAssertEqual(activeProducts[0].localizedTitle, nil)
      XCTAssertEqual(activeProducts[0].originalPurchase, "2e517bdd0613c16f21e5fab1")
      
      XCTAssertEqual(activeProducts[1].sku, "")
      XCTAssertEqual(activeProducts[1].localizedTitle, nil)
      XCTAssertEqual(activeProducts[1].isPromo, true)
      XCTAssertEqual(activeProducts[1].promoCode, "SPRING")
      
      let allActiveProducts = try await Iaphub.getActiveProducts(includeSubscriptionStates: ["retry_period", "paused"])
      XCTAssertEqual(allActiveProducts.count, 3)
      XCTAssertEqual(allActiveProducts[0].localizedTitle, "Renewable subscription")
      XCTAssertEqual(allActiveProducts[0].price, 11.99)
      XCTAssertEqual(allActiveProducts[0].currency, "USD")
      XCTAssertEqual(allActiveProducts[0].localizedPrice, "$11.99")
      
      XCTAssertEqual(allActiveProducts[1].localizedTitle, nil)
   }

}
