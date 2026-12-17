import XCTest
@testable import RinwaaCore

final class PrototypeSafetyTests: XCTestCase {
    func testPrototypeCannotClaimCallerCoverageOrBlockCalls() {
        XCTAssertFalse(PrototypeDirectory.hasAuthorizedDataset)
        XCTAssertTrue(PrototypeDirectory.identificationEntries.isEmpty)
        XCTAssertTrue(PrototypeDirectory.blockingEntries.isEmpty)
    }

    func testTheCompiledAdModeContainsNoLiveProvider() {
        let policy = AdDeliveryPolicy.localDemoOnly
        XCTAssertFalse(policy.productionAdRequestsAllowed)
        XCTAssertFalse(policy.containsAdvertisingSDK)
        XCTAssertFalse(policy.liveAdBuildApproved)
    }

    func testEveryCombinationOfFutureReadinessStillCannotActivatePrototypeAds() {
        let policy = AdDeliveryPolicy.localDemoOnly
        // Account/privacy/consent booleans cannot accidentally activate an SDK
        // in this build. Activation requires a separately reviewed code change.
        for bits in 0..<128 {
            let readiness = AdReadiness(
                providerAccountVerified: bits & 1 != 0,
                publisherAppAndAdUnitsVerified: bits & 2 != 0,
                privacyReviewPassed: bits & 4 != 0,
                ageTreatmentVerified: bits & 8 != 0,
                consentRefreshedThisSession: bits & 16 != 0,
                consentAllowsAdRequests: bits & 32 != 0,
                publishingOwnerApproved: bits & 64 != 0
            )
            XCTAssertFalse(policy.canRequestAds(readiness: readiness), "Readiness bits: \(bits)")
        }
    }
}
