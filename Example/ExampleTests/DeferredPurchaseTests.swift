//
//  DeferredPurchaseTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class DeferredPurchaseTests: IaphubTestCase {

   func test01_consumeDeferredPurchase() async throws {
      var requestCount = 0
      
      // The deferred purchase events should be consumed by default
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            requestCount += 1
            XCTAssertEqual(params["deferredPurchase"] as? String, nil)
            return [
               "productsForSale": [],
               "activeProducts": []
            ]
         }
         return nil
      }
      Iaphub.shared.user?.resetCache()
      try await Iaphub.getActiveProducts()
      XCTAssertEqual(requestCount, 1)
      
      // And should be disabled if the option is specified
      Iaphub.start(appId: "61718bfd9bf07f0c7d2357d1", apiKey: "Usaw9viZNrnYdNSwPIFFo7iUxyjK23K3", enableDeferredPurchaseListener: false)
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            requestCount += 1
            XCTAssertEqual(params["deferredPurchase"] as? String, "false")
            return [
               "productsForSale": [],
               "activeProducts": []
            ]
         }
         return nil
      }
      try await Iaphub.getActiveProducts()
      XCTAssertEqual(requestCount, 2)
   }
   
   func test02_getDeferredPurchaseEvent() async throws {
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            return [
               "productsForSale": [],
               "activeProducts": [],
               "events": [
                  [
                     "type": "purchase",
                     "tags": ["deferred"],
                     "transaction": [
                        "id": "21781dff9bf02f0c6d32c5a7",
                        "type": "consumable",
                        "purchase": "6e517bdd0313c56f11e7faz8",
                        "purchaseDate": "2022-06-22T01:34:40.462Z",
                        "platform": "ios",
                        "isFamilyShare": false,
                        "user": "21781dff9bf02f0c6d32c4b2",
                        "webhookStatus": "success"
                     ]
                  ]
               ]
            ]
         }
         return nil
      }
      // Force refresh
      Iaphub.shared.user?.resetCache()
      
      try await Iaphub.getActiveProducts()
      
      XCTAssertEqual(IaphubTestCase.delegate.deferredPurchases.count, 1)
      XCTAssertEqual(IaphubTestCase.delegate.deferredPurchases[0].id, "21781dff9bf02f0c6d32c5a7")
   }

}
