//
//  AuthTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class AuthTests: IaphubTestCase {

   func test01_getUserId() async throws {
      let userId = Iaphub.getUserId()
      
      XCTAssertEqual(userId?.split(separator: ":")[0], "a")
   }

   func test02_login() async throws {
      var loginTriggered = false
      // Mock login request
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (route.contains("/login")) {
            loginTriggered = true
         }
         return nil
      }
      try await Iaphub.login(userId: "42")
      XCTAssertEqual(Iaphub.shared.user?.id, "42")
      XCTAssertEqual(loginTriggered, false)
   }
   func test04_logoutAndPurchase() async throws {
      Iaphub.logout()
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
         else if (route.contains("/intent")) {
            return [
               "id": "3a517bdd0613c16f11e7faz3"
            ]
         }
         return nil
      }

      try await Iaphub.buy(sku: "consumable")
   }
   
   func test05_loginWithServer() async throws {
      var loginTriggered = false
      // Mock login request
      Iaphub.shared.user?.api?.network.mock = {(type, route, params) in
         if (route.contains("/login")) {
            loginTriggered = true
            XCTAssertEqual(params["userId"] as? String, "42")
            XCTAssertEqual(route.contains("a:"), true)
         }
         return nil
      }
      try await Iaphub.login(userId: "42")
      XCTAssertEqual(Iaphub.shared.user?.id, "42")
      XCTAssertEqual(loginTriggered, true)
      
      Iaphub.logout()
      loginTriggered = false
      try await Iaphub.login(userId: "43")
      XCTAssertEqual(Iaphub.shared.user?.id, "43")
      XCTAssertEqual(loginTriggered, false)
   }
   
   func test04_logout() async throws {
      Iaphub.logout()
   }

}
