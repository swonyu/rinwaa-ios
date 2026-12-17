import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "interfaceLanguage")
            invalidateResult()
        }
    }
    @Published var query = "" {
        didSet { if query != oldValue { invalidateResult() } }
    }
    @Published var result: SaudiNumber?
    @Published var validationMessage: String?
    @Published var hasSearched = false
    @Published var showDemo = false
    @Published var previewAds = false
    @Published var copied = false

    init() {
        language = AppLanguage(rawValue: UserDefaults.standard.string(forKey: "interfaceLanguage") ?? "ar") ?? .arabic
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--uitest-english") { language = .english }
        if ProcessInfo.processInfo.arguments.contains("--uitest-arabic") { language = .arabic }
        #endif
    }

    func text(_ arabic: String, _ english: String) -> String { language.text(arabic, english) }

    func search() {
        copied = false
        hasSearched = true
        result = nil
        validationMessage = nil
        do {
            result = try SaudiNumber.parse(query)
        } catch {
            // Do not log the query or retain the selected number beyond this view session.
            validationMessage = text(
                "لم نتعرّف على هذه الصيغة. أدخل رقمًا سعوديًا واحدًا مثل 05X XXX XXXX أو +966 5X XXX XXXX، دون تحويلة أو حروف. لا تضف الصفر بعد +966.",
                "This format is not supported. Enter one Saudi number, such as 05X XXX XXXX or +966 5X XXX XXXX, without an extension or letters. Do not put a zero after +966."
            )
        }
    }

    func invalidateResult() {
        result = nil
        validationMessage = nil
        hasSearched = false
        copied = false
    }

    func clearSession() {
        query = ""
        invalidateResult()
        showDemo = false
    }

    func resetLocalData() {
        clearSession()
        previewAds = false
        language = .arabic
        UserDefaults.standard.removeObject(forKey: "interfaceLanguage")
    }

    func kindLabel(_ kind: SaudiNumberKind) -> String {
        switch kind {
        case .mobile: return text("صيغة جوّال سعودي", "Saudi mobile format")
        case .fixedLine: return text("صيغة هاتف ثابت سعودي", "Saudi fixed-line format")
        case .tollFree: return text("صيغة رقم مجاني", "Freephone number format")
        case .unified: return text("صيغة رقم موحّد", "Unified number format")
        case .shortCode: return text("رقم خدمة قصير", "Short service code")
        }
    }
}
