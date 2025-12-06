//
//  TagsTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class TagsTests: IaphubTestCase {
   
   override class func getOptions() -> IaphubTestCaseOptions {
      var options = super.getOptions()
      options.appId = "69345816b334869c92d2cee3"
      options.apiKey = "We4TWSvkbAhPGI0JbMc7QRZEEfmujWAZ"
      return options
   }

   func test01_addTag() async throws {
      var productsForSale = try await Iaphub.getProductsForSale()
      XCTAssertEqual(productsForSale.count, 2)
      
      try await Iaphub.setUserTags(tags: ["group": "1"])
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      XCTAssertEqual(Iaphub.shared.user?.needsFetch, true)
      productsForSale = try await Iaphub.getProductsForSale()
      
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      XCTAssertEqual(productsForSale.count, 1)
      XCTAssertEqual(productsForSale[0].sku, "renewable_subscription")
   }

   func test02_deleteTag() async throws {
      try await Iaphub.setUserTags(tags: ["group": ""])
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      
      let productsForSale = try await Iaphub.getProductsForSale()
      XCTAssertEqual(productsForSale.count, 2)
   }

}
