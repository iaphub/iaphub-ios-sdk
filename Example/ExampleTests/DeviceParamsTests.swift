//
//  DeviceParamsTests.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
@testable import Iaphub

@available(iOS 14.0, *)
class DeviceParamsTests: IaphubTestCase {

   override class func getOptions() -> IaphubTestCaseOptions {
      var options = super.getOptions()
      options.appId = "69345816b334869c92d2cee3"
      options.apiKey = "We4TWSvkbAhPGI0JbMc7QRZEEfmujWAZ"
      return options
   }

   func test01_setDeviceParams() async throws {
      var productsForSale = try await Iaphub.getProductsForSale()
      XCTAssertEqual(productsForSale.count, 2)

      Iaphub.setDeviceParams(params: ["appVersion": "2.0.0"])
      XCTAssertEqual(Iaphub.shared.deviceParams.count, 1)
      XCTAssertEqual(Iaphub.shared.user?.needsFetch, true)
      productsForSale = try await Iaphub.getProductsForSale()
      
      XCTAssertEqual(IaphubTestCase.delegate.errorCount, 0)
      XCTAssertEqual(productsForSale.count, 1)
   }
   
   func test02_deleteDeviceParams() async throws {
      Iaphub.setDeviceParams(params: [:])
      XCTAssertEqual(Iaphub.shared.deviceParams.count, 0)
      XCTAssertEqual(Iaphub.shared.user?.needsFetch, true)
      
      let productsForSale = try await Iaphub.getProductsForSale()
      XCTAssertEqual(productsForSale.count, 2)
   }

}
