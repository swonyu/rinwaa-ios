import SwiftUI

struct PrivacyView: View {
    @EnvironmentObject private var model: AppModel
    @State private var confirmReset = false
    @State private var didReset = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(model.text("الوضوح يشملك أيضًا.", "Clarity includes your privacy.")).font(.largeTitle.weight(.bold))
                    Text(model.text("هذه هي البيانات التي يستخدمها هذا الإصدار فعلًا.", "This is the data this build actually uses.")).foregroundStyle(Palette.muted)
                    Surface {
                        InfoRow(symbol: "iphone", title: model.text("رقمك يبقى في الجلسة", "Your number stays in the session"), detail: model.text("التحقق من الصيغة يجري على جهازك. لا يوجد سجل بحث محفوظ. تُمسح الأرقام والنتائج من الشاشة عند مغادرة التطبيق.", "Formatting runs on your device. No search history is saved. Numbers and results are cleared from the screen when you leave the app."))
                        Divider()
                        InfoRow(symbol: "person.crop.circle", title: model.text("جهات الاتصال اختيارية", "Contacts are optional"), detail: model.text("تختار رقمًا واحدًا عبر نافذة Apple. لا نقرأ دفتر العناوين كاملًا، ولا نحتفظ بالأسماء أو نرفعها.", "Choose one number through Apple’s picker. We do not read your entire address book, retain contact names, or upload them."))
                        Divider()
                        InfoRow(symbol: "network.slash", title: model.text("لا اتصال بخادم في هذه النسخة", "No server connection in this build"), detail: model.text("لا يوجد مزود دليل أو تحليلات أو حزمة إعلانات. لا تُرسل الأرقام وجهات الاتصال إلى أي مزود إعلانات.", "There is no directory provider, analytics service, or ad SDK. Numbers and contacts are not sent to advertising providers."))
                    }
                    Surface {
                        Text(model.text("أنت تتحكم", "You are in control")).font(.title3.weight(.bold))
                        NavigationLink { PrivacyNoticeView().environmentObject(model) } label: {
                            Label(model.text("تفاصيل الخصوصية", "Privacy details"), systemImage: "doc.text").frame(minHeight: 48)
                        }.accessibilityIdentifier("privacyDetails")
                        NavigationLink { RightsView().environmentObject(model) } label: {
                            Label(model.text("التصحيح والحذف", "Correction and removal"), systemImage: "pencil.line").frame(minHeight: 48)
                        }.accessibilityIdentifier("rightsLink")
                        Button(role: .destructive) { confirmReset = true } label: {
                            Label(model.text("مسح الجلسة وإعادة الإعدادات", "Clear session and reset settings"), systemImage: "trash")
                                .frame(minHeight: 48)
                        }.accessibilityIdentifier("resetData")
                        if didReset { Text(model.text("مُسحت الجلسة وأُعيدت الإعدادات.", "Session cleared and settings reset.")).font(.footnote).accessibilityIdentifier("resetConfirmation") }
                    }
                    Surface {
                        Text(model.text("دعم التطبيق، بهدوء", "A quiet way to support the app")).font(.title3.weight(.bold))
                        Text(model.text("نخطط لمساحة رعاية صغيرة في الصفحات غير العاجلة. البحث والخصوصية والتعرّف على المتصل لا تتطلب مشاهدة إعلان.", "We plan a small sponsored placement on nonurgent information screens. Search, privacy controls, and caller identification will not require watching an ad."))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                        Toggle(model.text("عرض معاينة إعلان تجريبي", "Show a test ad preview"), isOn: $model.previewAds)
                            .font(.subheadline).frame(minHeight: 48).accessibilityIdentifier("adPreviewToggle")
                        Text(model.text("معاينة محلية فقط. لا إعلانات مباشرة، ولا تتبع، ولا أرباح في هذه النسخة.", "Local preview only. No live ads, tracking, or revenue in this build.")).font(.footnote).foregroundStyle(Palette.muted)
                    }
                    if model.previewAds { MockAdCard().environmentObject(model) }
                    Surface {
                        HStack {
                            Text(model.text("لغة الواجهة", "Interface language"))
                            Spacer()
                            Button(model.language.isArabic ? "English" : "العربية") { model.language = model.language.isArabic ? .english : .arabic }
                                .frame(minHeight: 48).accessibilityIdentifier("settingsLanguage")
                        }.font(.subheadline)
                        Text(model.text("رِنْواء · نسخة تطوير 0.1\nدليل غير متصل · لم يُنشر في المتجر", "Rinwaa · development build 0.1\nNo directory connected · not released on the App Store")).font(.footnote).foregroundStyle(Palette.muted)
                    }
                }.padding(20)
            }.background(Palette.cream).navigationTitle(model.text("خصوصيتك", "Privacy")).navigationBarTitleDisplayMode(.inline)
                .alert(model.text("مسح الجلسة والإعدادات؟", "Clear session and settings?"), isPresented: $confirmReset) {
                    Button(model.text("مسح", "Clear"), role: .destructive) { model.resetLocalData(); didReset = true }
                    Button(model.text("إلغاء", "Cancel"), role: .cancel) {}
                } message: {
                    Text(model.text("سيُمسح الرقم الحالي وتُغلق المعاينة وتعود اللغة للعربية. لا تتغير جهات اتصالك أو إعدادات الهاتف.", "The current number and previews will be cleared and the language reset to Arabic. Your contacts and Phone settings are not changed."))
                }
        }
    }
}

struct MockAdCard: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        Surface {
            HStack(alignment: .top) {
                Label(model.text("إعلان تجريبي", "Test ad preview"), systemImage: "rectangle.dashed").font(.caption.weight(.bold))
                    .accessibilityIdentifier("mockAdLabel")
                Spacer()
                Button { model.previewAds = false } label: { Image(systemName: "xmark").frame(width: 44, height: 44) }
                    .accessibilityLabel(model.text("إخفاء معاينة الإعلان", "Dismiss ad preview")).accessibilityIdentifier("dismissAd")
            }
            Text(model.text("مساحة صغيرة. اختيارك يبقى لك.", "A small space. Your choice stays yours.")).font(.headline)
            Text(model.text("هذا تصميم توضيحي للرعاية، وليس إعلانًا من شبكة إعلانية. لا يستخدم رقم البحث أو جهات اتصالك.", "This is a local sponsored-card design, not an ad from an ad network. It does not use your search number or contacts."))
                .font(.subheadline).foregroundStyle(Palette.muted)
        }.overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Palette.teal.opacity(0.25), style: StrokeStyle(lineWidth: 1, dash: [6, 5])))
    }
}

struct PrivacyNoticeView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(model.text("خصوصية النسخة التجريبية", "Prototype privacy notice")).font(.largeTitle.weight(.bold))
                section("ما نعالجه", "What is processed", "رقم تكتبه أو تختاره صراحةً من نافذة Apple، للتحقق من صيغته على الجهاز. لا نستورد أسماء جهات الاتصال.", "A number you type or explicitly choose through Apple’s picker, to check its format on-device. Contact names are not imported.")
                section("ما يُحفظ", "What is saved", "يُحفظ اختيار لغة الواجهة فقط في إعدادات التطبيق. رقم البحث والنتيجة ومعاينة الإعلان مؤقتة، ولا يوجد سجل بحث. قد تحتفظ لوحة مفاتيحك أو نظام iOS ببيانات وفق إعداداتهما.", "Only the interface-language choice is saved in app preferences. The search number, result, and ad preview are temporary. There is no saved search history. Your keyboard or iOS may handle data under their own settings.")
                section("النسخ باختيارك", "Copying is your choice", "عند الضغط على نسخ، نضع الصيغة الدولية في حافظة هذا الجهاز لمدة دقيقة دون مزامنتها عبر Universal Clipboard. لا نقرأ الحافظة تلقائيًا. قد تتمكن تطبيقات أخرى من قراءة الرقم إذا سمحت لها قبل انتهاء المدة.", "Tapping Copy places the international format on this device’s pasteboard for one minute without Universal Clipboard syncing. We do not read the pasteboard automatically. Other apps may access it if you allow them before it expires.")
                section("المشاركة والإعلانات", "Sharing and advertising", "لا يتصل هذا الإصدار بخادم ولا يضم تحليلات أو حزمة إعلانات. معاينة الإعلان محلية. لا تُرسل الأرقام أو الأسماء أو جهات الاتصال إلى الإعلانات، ولن تُستخدم لتخصيصها.", "This build makes no server requests and includes no analytics or advertising SDK. The ad preview is local. Numbers, names, and contacts are not sent to advertising and will not be used to personalize it.")
                section("المسح والتحكم", "Deletion and control", "يمكنك مسح الرقم فورًا أو مسح الجلسة والإعدادات من صفحة خصوصيتك. يُمسح الرقم عند مغادرة التطبيق. حذف التطبيق يزيل تفضيلاته المحلية. هذه الإجراءات لا تحذف جهات اتصالك أو تغيّر سجل الهاتف.", "Clear the number immediately or reset the session and settings from Privacy. The number is cleared when you leave the app. Deleting the app removes its local preferences. These controls do not delete your contacts or change Phone history.")
                section("قبل الإطلاق العام", "Before public release", "يلزم مصدر بيانات مصرح، وقناة تواصل حقيقية للخصوصية، وآلية تصحيح وحذف عاملة، ومراجعة أي مزود أو نقل دولي للبيانات. هذه الصفحة تصف النسخة الحالية وليست إعلانًا عن اكتمال الامتثال أو الجاهزية للنشر.", "An authorized dataset, real privacy contact, working correction/removal service, and review of providers and international transfers are required. This page describes the current build; it does not claim complete legal or release readiness.")
                Text(model.text("آخر مراجعة: 15 نوفمبر 2026", "Last reviewed: 15 November 2026")).font(.footnote).foregroundStyle(Palette.muted)
            }.padding(24)
        }.background(Palette.cream).navigationTitle(model.text("الخصوصية", "Privacy details")).navigationBarTitleDisplayMode(.inline)
    }
    private func section(_ arTitle: String, _ enTitle: String, _ ar: String, _ en: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.text(arTitle, enTitle)).font(.headline)
            Text(model.text(ar, en)).font(.body).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
        }.accessibilityElement(children: .combine)
    }
}

struct RightsView: View {
    @EnvironmentObject private var model: AppModel
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(model.text("حقّك في التصحيح والحذف", "Correction and removal")).font(.largeTitle.weight(.bold))
                Surface {
                    Label(model.text("لا توجد سجلات عامة حاليًا", "There are no public records yet"), systemImage: "tray").font(.headline).accessibilityIdentifier("rightsEmptyState")
                    Text(model.text("هذه النسخة لا تنشر أسماء أو أرقامًا في دليل عام. لذلك لا يوجد سجل لتصحيحه أو طلب لإرساله. لن نطلب منك إثبات هوية أو رقمًا إضافيًا.", "This build does not publish names or numbers in a public directory. There is no listing to correct and no request to submit. We will not ask you for identity documents or another phone number."))
                }
                Text(model.text("لبياناتك على الجهاز: استخدم مسح الرقم أو مسح الجلسة والإعدادات. لا نحذف أي جهة من دفتر عناوينك.", "For your on-device data, use Clear number or Clear session and reset settings. We never delete anyone from your address book."))
                Text(model.text("قبل تفعيل أي دليل حقيقي، يجب توفير قناة واضحة للنفاذ والتصحيح والحذف وسحب الموافقة، والتحقق المناسب من الطلب دون جمع بيانات زائدة، وتحديث أي نسخة لدى مزود البيانات أو iOS.", "Before a real directory is enabled, there must be a clear channel for access, correction, removal and consent withdrawal, proportionate request verification, and updates to provider and iOS copies."))
                    .foregroundStyle(Palette.muted)
            }.padding(24)
        }.background(Palette.cream).navigationTitle(model.text("التصحيح والحذف", "Correction and removal")).navigationBarTitleDisplayMode(.inline)
    }
}
