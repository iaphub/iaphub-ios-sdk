//
//  PurchaseTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class BuyTests: IaphubTestCase {
   
   func test01_buy() async throws {
      var receiptParams: Dictionary<String, Any> = [:]
      
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (route.contains("/receipt")) {
            receiptParams = params
            return [
               "status": "success",
               "oldTransactions": [],
               "newTransactions": [
                  [
                     "id": "5e517bdd0613c16f11e7fae0",
                     "type": "consumable",
                     "sku": "consumable",
                     "purchase": "2e517bdd0613c16f11e7faz2",
                     "purchaseDate": "2020-05-22T01:34:40.462Z",
                     "webhookStatus": "success",
                     "price": 2.99,
                     "currency": "EUR",
                     "localizedPrice": "2.99€"
                  ]
               ]
            ]
         }
         else if (route.contains("/intent")) {
            return [
               "id": "3a517bdd0613c16f11e7faz4"
            ]
         }
         return nil
      }

      let transaction = try await Iaphub.buy(sku: "consumable")
      
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      XCTAssertEqual(IaphubTestCase.delegate.userUpdateCount, 0)
      XCTAssertEqual(IaphubTestCase.delegate.processReceiptCount, 1)
      
      XCTAssertEqual(receiptParams["context"] as? String, "purchase")
      XCTAssertEqual(receiptParams["purchaseIntent"] as? String, "3a517bdd0613c16f11e7faz4")
      XCTAssertEqual((receiptParams["pricings"] as? [[String: Any]])?.first?["sku"] as? String, "consumable")
      
      XCTAssertEqual(transaction.sku, "consumable")
      XCTAssertEqual(transaction.type, "consumable")
      XCTAssertEqual(transaction.localizedTitle, "Consumable")
      XCTAssertEqual(transaction.localizedDescription, "This is a consumable")
      XCTAssertEqual(transaction.localizedPrice, "2.99€")
      XCTAssertEqual(transaction.price, 2.99)
      XCTAssertEqual(transaction.currency, "EUR")
      XCTAssertEqual(transaction.purchase, "2e517bdd0613c16f11e7faz2")
      XCTAssertEqual(transaction.webhookStatus, "success")
      XCTAssertEqual(transaction.purchaseDate?.timeIntervalSince1970, 1590111280.462)
   }
   
   func test02_buy_user_conflict() async throws {
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (type == "GET" && route.contains("/user")) {
            return [
               "id": "61781dff9bf07f0c7d32c8b6",
               "productsForSale": [
                  [
                     "id": "61781dff9bf07f0c7d32c9a7",
                     "sku": "renewable_subscription",
                     "type": "renewable_subscription",
                     "subscriptionPeriodType": "normal"
                  ]
               ],
               "activeProducts": []
            ]
         }
         else if (route.contains("/receipt")) {
            return [
               "status": "success",
               "oldTransactions": [],
               "newTransactions": [
                  [
                     "id": "5e517bdd0613c16f11e7fae0",
                     "type": "renewable_subscription",
                     "sku": "renewable_subscription",
                     "user": "61781dff9bf07f0c7d32c8b5",
                     "purchase": "2e517bdd0613c16f11e7fbt1",
                     "purchaseDate": "2021-05-22T01:34:40.462Z",
                     "expirationDate": "2025-05-22T01:34:40.462Z",
                     "subscriptionState": "active",
                     "subscriptionPeriodType": "normal",
                     "isSubscriptionRenewable": true,
                     "isSubscriptionPaused": false,
                     "webhookStatus": "success"
                  ]
               ]
            ]
         }
         return nil
      }

      var err: IHError? = nil
      do {
         let _ = try await Iaphub.buy(sku: "renewable_subscription")
      }
      catch {
         err = error as? IHError
      }
      
      XCTAssertEqual(err?.code, "user_conflict")
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 1)
   }

}
