import SwiftUI
import CallKit

@MainActor
final class CallerDirectoryState: ObservableObject {
    enum Status { case checking, disabled, enabledEmpty, unavailable, unknown, failed }
    @Published var status: Status = .checking
    @Published var busy = false
    @Published var lastAction: Action?
    enum Action { case emptyReloaded, reloadFailed, settingsFailed }
    private var identifier: String { (Bundle.main.bundleIdentifier ?? "com.salehalayed.rinwaa.dev") + ".caller-directory" }

    func refresh() {
        #if targetEnvironment(simulator)
        status = .unavailable
        #else
        status = .checking
        CXCallDirectoryManager.sharedInstance.getEnabledStatusForExtension(withIdentifier: identifier) { [weak self] status, error in
            DispatchQueue.main.async {
                guard let self else { return }
                if error != nil { self.status = .failed; return }
                switch status {
                case .enabled: self.status = .enabledEmpty
                case .disabled: self.status = .disabled
                case .unknown: self.status = .unknown
                @unknown default: self.status = .unknown
                }
            }
        }
        #endif
    }

    func openSettings() {
        CXCallDirectoryManager.sharedInstance.openSettings { [weak self] error in
            DispatchQueue.main.async { if error != nil { self?.lastAction = .settingsFailed } }
        }
    }

    func reloadEmptyDirectory() {
        guard !busy else { return }
        busy = true
        lastAction = nil
        CXCallDirectoryManager.sharedInstance.reloadExtension(withIdentifier: identifier) { [weak self] error in
            DispatchQueue.main.async {
                self?.busy = false
                self?.lastAction = error == nil ? .emptyReloaded : .reloadFailed
                self?.refresh()
            }
        }
    }
}

struct CallerIDView: View {
    @EnvironmentObject private var model: AppModel
    @StateObject private var directory = CallerDirectoryState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(model.text("قبل أن تردّ", "Before you answer")).font(.largeTitle.weight(.bold))
                    Text(model.text("التعرّف على المتصل يحتاج بيانات موثوقة. إليك الحالة الفعلية لهذا الإصدار.", "Caller identification needs trusted data. Here is the actual status of this build."))
                        .font(.body).foregroundStyle(Palette.muted)
                    Surface {
                        Label(statusTitle, systemImage: "phone.badge.waveform").font(.headline).accessibilityIdentifier("callerStatus")
                        Text(statusDetail).font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
                        Divider()
                        VStack(alignment: .leading, spacing: 12) {
                            LabeledContent(model.text("أسماء متاحة للتعرّف", "Available identification entries"), value: "0")
                            LabeledContent(model.text("أرقام في قائمة الحظر", "Numbers in the blocking list"), value: "0")
                        }.font(.subheadline)
                        Text(model.text("القائمتان فارغتان عمدًا. تفعيل الإضافة لا يمنح تغطية للأرقام.", "Both lists are intentionally empty. Enabling the extension does not provide number coverage."))
                            .font(.footnote).foregroundStyle(Palette.amber)
                        if directory.status != .unavailable {
                            Button { directory.openSettings() } label: { Text(model.text("فتح إعدادات التعرّف على المتصل", "Open caller-identification settings")) }
                                .buttonStyle(FilledAction()).accessibilityIdentifier("openCallerSettings")
                            Button { directory.reloadEmptyDirectory() } label: {
                                HStack { if directory.busy { ProgressView() }; Text(model.text("إعادة تحميل القائمة الفارغة", "Reload the empty directory")) }.frame(minHeight: 48)
                            }.disabled(directory.busy || directory.status != .enabledEmpty).accessibilityIdentifier("reloadDirectory")
                        }
                        Button { directory.refresh() } label: { Label(model.text("تحديث الحالة", "Refresh status"), systemImage: "arrow.clockwise").frame(minHeight: 44) }
                            .accessibilityIdentifier("refreshCallerStatus")
                        if let action = directory.lastAction {
                            Text(actionMessage(action)).font(.subheadline).foregroundStyle(Palette.amber).accessibilityIdentifier("callerActionMessage")
                        }
                    }
                    Surface {
                        InfoRow(symbol: "externaldrive", title: model.text("قائمة يحمّلها iOS", "A directory loaded by iOS"), detail: model.text("تتعرف إضافة Call Directory على الأرقام الموجودة في قائمة مصرح بها. لا تنفذ بحثًا على الإنترنت عند كل مكالمة. تطابق جهات الاتصال يسبق تطابق الدليل.", "Call Directory matches numbers against an authorized loaded list. It does not run an internet search for every call. Contacts matches take precedence."))
                        Divider()
                        InfoRow(symbol: "questionmark.shield", title: model.text("المطابقة ليست إثباتًا للهوية", "A match is not authentication"), detail: model.text("قد يُنتحل رقم المتصل. الأرقام المخفية لا يمكن مطابقتها بهذه الطريقة. غياب نتيجة لا يعني أن المكالمة آمنة.", "Caller numbers can be spoofed. Withheld numbers cannot be matched this way. A missing result does not mean a call is safe."))
                    }
                    Surface {
                        InfoRow(symbol: "hand.raised", title: model.text("الحظر، بوضوح", "Blocking, clearly explained"), detail: model.text("لا يحظر هذا الإصدار أي مكالمة. قائمة الحظر الآلي تحتاج مصدرًا مصرحًا وأدلة على الإزعاج. لن نحظر كل الأرقام المجهولة أو بادئات كاملة.", "This build blocks no calls. Automatic blocking needs an authorized source and confirmed spam evidence. We will not block all unknown numbers or entire prefixes."))
                        Text(model.text("للحظر الشخصي الآن: افتح تطبيق الهاتف من Apple، ثم معلومات الرقم، واختر حظر المتصل. قد تختلف أسماء القوائم حسب إصدار iOS.", "For personal blocking now, open Apple’s Phone app, open the number’s information, and choose Block Caller. Menu names may vary by iOS version."))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Text(model.text("لا يقرأ رِنْواء سجل مكالماتك. البحث المباشر عبر Live Caller ID غير مضاف في هذا الإصدار.", "Rinwaa does not read your call history. Live Caller ID Lookup is not implemented in this build."))
                        .font(.footnote).foregroundStyle(Palette.muted)
                }.padding(20)
            }.background(Palette.cream).navigationTitle(model.text("المكالمات", "Caller ID")).navigationBarTitleDisplayMode(.inline)
                .task { directory.refresh() }
                .onChange(of: scenePhase) { _, phase in if phase == .active { directory.refresh() } }
        }
    }

    private var statusTitle: String {
        switch directory.status {
        case .checking: return model.text("جارٍ قراءة حالة الإضافة", "Checking extension status")
        case .disabled: return model.text("الإضافة غير مفعّلة", "Extension is disabled")
        case .enabledEmpty: return model.text("الإضافة مفعّلة · الدليل فارغ", "Extension enabled · directory empty")
        case .unavailable: return model.text("يتطلب التحقق جهاز iPhone", "Verification requires an iPhone")
        case .unknown: return model.text("حالة الإضافة غير معروفة", "Extension status is unknown")
        case .failed: return model.text("تعذّر قراءة حالة الإضافة", "Could not read extension status")
        }
    }

    private var statusDetail: String {
        switch directory.status {
        case .unavailable: return model.text("المحاكي لا يثبت عمل التعرّف على مكالمة هاتفية حقيقية. نحتاج اختبار الإضافة على جهاز فعلي.", "The simulator cannot prove real cellular caller identification. The extension must be tested on a physical device.")
        case .disabled: return model.text("يمكن تفعيل إضافة رِنْواء من إعدادات iOS. لا توجد أسماء أو أرقام حظر في هذه النسخة التجريبية.", "Rinwaa can be enabled in iOS Settings. This prototype contains no caller names or blocking numbers.")
        case .enabledEmpty: return model.text("أبلغ iOS أن الإضافة مفعّلة. لا يوجد مصدر بيانات معتمد، لذلك لا ندّعي التعرّف على أي رقم.", "iOS reports the extension is enabled. No authorized data source exists, so we do not claim to identify any number.")
        case .checking: return model.text("نقرأ حالة iOS فقط. لا نصل إلى المكالمات أو سجلها.", "Checking iOS status only. Calls and call history are not accessed.")
        case .unknown, .failed: return model.text("قد تكون الإضافة غير متاحة أو لم تكتمل تهيئتها. راجع إعدادات iOS ثم حاول تحديث الحالة.", "The extension may be unavailable or not configured. Check iOS Settings, then refresh the status.")
        }
    }

    private func actionMessage(_ action: CallerDirectoryState.Action) -> String {
        switch action {
        case .emptyReloaded: return model.text("اكتمل تحميل القائمة الفارغة. لا توجد أسماء أو أرقام حظر.", "The empty directory was reloaded. It contains no names or blocking numbers.")
        case .reloadFailed: return model.text("لم يكتمل التحميل. لا نفترض أن القائمة طُبقت. تحقق من تفعيل الإضافة وحاول مجددًا.", "Reload did not complete. We do not assume the directory was applied. Check that the extension is enabled and try again.")
        case .settingsFailed: return model.text("تعذّر فتح الإعدادات. افتح إعدادات الهاتف في iOS وابحث عن حظر المكالمات والتعرّف عليها.", "Settings could not be opened. Open iOS Phone settings and find Call Blocking & Identification.")
        }
    }
}
