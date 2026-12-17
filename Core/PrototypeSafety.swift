import Foundation

/// The shape expected by Call Directory. There is intentionally no public
/// initializer or importer: this prototype has no authorized directory source.
public struct CallerIdentificationEntry: Equatable, Sendable {
    public let number: Int64
    public let label: String
}

/// The core has an immutable empty source. The extension independently exports
/// no entries; its bundled behavior must also be checked in native packaging QA.
/// A masked demonstration card must never become a Call Directory entry.
/// Introducing a real source requires a new implementation and rights review;
/// flipping a preference cannot enable coverage or unverified blocking.
public enum PrototypeDirectory {
    public static let hasAuthorizedDataset = false
    public static let identificationEntries: [CallerIdentificationEntry] = []
    public static let blockingEntries: [Int64] = []
}

/// Future readiness facts are deliberately separate from the compiled delivery
/// mode. They contain no searched number, contact, search query or user identity.
/// They are review inputs, not a substitute for UMP, ATT, age or legal review.
public struct AdReadiness: Equatable, Sendable {
    public var providerAccountVerified: Bool
    public var publisherAppAndAdUnitsVerified: Bool
    public var privacyReviewPassed: Bool
    public var ageTreatmentVerified: Bool
    public var consentRefreshedThisSession: Bool
    public var consentAllowsAdRequests: Bool
    public var publishingOwnerApproved: Bool

    public init(
        providerAccountVerified: Bool = false,
        publisherAppAndAdUnitsVerified: Bool = false,
        privacyReviewPassed: Bool = false,
        ageTreatmentVerified: Bool = false,
        consentRefreshedThisSession: Bool = false,
        consentAllowsAdRequests: Bool = false,
        publishingOwnerApproved: Bool = false
    ) {
        self.providerAccountVerified = providerAccountVerified
        self.publisherAppAndAdUnitsVerified = publisherAppAndAdUnitsVerified
        self.privacyReviewPassed = privacyReviewPassed
        self.ageTreatmentVerified = ageTreatmentVerified
        self.consentRefreshedThisSession = consentRefreshedThisSession
        self.consentAllowsAdRequests = consentAllowsAdRequests
        self.publishingOwnerApproved = publishingOwnerApproved
    }
}

/// A local design demonstration with no advertising SDK, identifiers, network
/// provider, consent prompt or tracking. There is no live mode in this build.
public struct AdDeliveryPolicy: Equatable, Sendable {
    public static let localDemoOnly = AdDeliveryPolicy()

    public let productionAdRequestsAllowed = false
    public let containsAdvertisingSDK = false
    public let liveAdBuildApproved = false

    private init() {}

    /// Even an all-true future readiness record cannot activate a prototype.
    public func canRequestAds(readiness: AdReadiness) -> Bool { false }
}
