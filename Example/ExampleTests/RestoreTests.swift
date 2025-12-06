//
//  RestoreTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class RestoreTests: IaphubTestCase {

   func test01_restore() async throws {
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (route.contains("/receipt")) {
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
                     "webhookStatus": "success"
                  ]
               ]
            ]
         }
         return nil
      }

      try await Iaphub.restore()
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      // StoreKit V2 doesn't return a receipt if no transactions found during restore
      if (Iaphub.shared.storekit?.version == 1) {
         XCTAssertEqual(IaphubTestCase.delegate.processReceiptCount, 1)
      }
   }

}
