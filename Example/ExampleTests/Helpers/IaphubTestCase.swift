//
//  IaphubTestCase.swift
//  ExampleTests
//
//  Created by Iaphub on 12/05/25.
//

import XCTest
import StoreKitTest
@testable import Iaphub

class IaphubTestsDelegate: NSObject, IaphubDelegate {
   
   var buyRequests: [String] = []
   var deferredPurchases: [IHReceiptTransaction] = []
   var userUpdateCount = 0
   var processReceiptCount = 0
   var errorCount = 0
   
   func didReceiveBuyRequest(sku: String) {
      self.buyRequests.append(sku)
   }

   func didReceiveDeferredPurchase(transaction: IHReceiptTransaction) {
      self.deferredPurchases.append(transaction)
   }
    
   func didReceiveUserUpdate() {
      self.userUpdateCount += 1
   }

   func didProcessReceipt(err: IHError?, receipt: IHReceipt?) {
      self.processReceiptCount += 1
   }
   
   func didReceiveError(err: IHError) {
      self.errorCount += 1
      print("---> Error: \(err.localizedDescription)")
   }
   
}

@available(iOS 14.0, *)
class IaphubTestCase: XCTestCase {
   
   static var delegate: IaphubTestsDelegate!
   static var testSession: SKTestSession!
   
   struct IaphubTestCaseOptions {
      var appId: String = "61718bfd9bf07f0c7d2357d1"
      var apiKey: String = "Usaw9viZNrnYdNSwPIFFo7iUxyjK23K3"
      var allowAnonymousPurchase: Bool = true
      var enableStorekitV2: Bool = true // Update this variable to switch StoreKit V1/V2
   }
   
   class func getOptions() -> IaphubTestCaseOptions {
      return IaphubTestCaseOptions()
   }
   
   override class func setUp() {
      super.setUp()
      
      do {
         self.testSession = try SKTestSession(configurationFileNamed: "Configuration")
         self.testSession.disableDialogs = true
         self.testSession.clearTransactions()
      } catch {
         print("Error setting up SKTestSession: \(error)")
      }
      
      self.delegate = IaphubTestsDelegate()
      Iaphub.delegate = self.delegate
      Iaphub.shared.testing.logs = false
      Iaphub.shared.testing.billingUnavailable = false
      // Get options
      let options = self.getOptions()
      // Delete cache
      _ = IHUtil.deleteFromKeychain(key: "iaphub_user_a_" + options.appId)
      _ = IHUtil.deleteFromKeychain(key: "iaphub_user_" + options.appId)
      // Start IAPHUB
      Iaphub.start(
         appId: options.appId,
         apiKey: options.apiKey,
         allowAnonymousPurchase: options.allowAnonymousPurchase,
         enableStorekitV2: options.enableStorekitV2
      )
      // Logout in case we were previously logged in
      Iaphub.logout()
      // Reset device params
      Iaphub.setDeviceParams(params: [:])
   }

}
