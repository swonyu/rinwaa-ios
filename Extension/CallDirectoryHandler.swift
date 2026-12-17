import CallKit

final class CallDirectoryHandler: CXCallDirectoryProvider, CXCallDirectoryExtensionContextDelegate {
    override func beginRequest(with context: CXCallDirectoryExtensionContext) {
        context.delegate = self
        // Intentionally no dataset: never export demo cards or user-selected contacts.
        // On incremental reload, remove previously loaded entries so a corrected build
        // cannot preserve entries left by a prior prototype installation.
        if context.isIncremental {
            context.removeAllBlockingEntries()
            context.removeAllIdentificationEntries()
        }
        context.completeRequest()
    }

    func requestFailed(for extensionContext: CXCallDirectoryExtensionContext, withError error: Error) {
        // The containing app exposes reload failure. No phone number or error payload is logged.
    }
}
