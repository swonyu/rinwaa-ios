import SwiftUI
import UIKit

struct SearchView: View {
    @EnvironmentObject private var model: AppModel
    @FocusState private var inputFocused: Bool
    @State private var explainContacts = false
    @State private var showContactPicker = false
    @State private var contactPickerPending = false
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    hero
                    searchCard
                    if let result = model.result {
                        resultCard(result)
                    } else if let message = model.validationMessage {
                        Surface {
                            Label(model.text("راجع الرقم", "Check the number"), systemImage: "exclamationmark.circle").font(.headline)
                            Text(message).font(.subheadline).foregroundStyle(Palette.muted).accessibilityIdentifier("inputError")
                        }
                    } else {
                        welcomeCard
                    }
                    Button {
                        inputFocused = false
                        model.showDemo = true
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.on.rectangle")
                            Text(model.text("شاهد مثالًا للواجهة", "See a sample result"))
                            Spacer()
                            Image(systemName: "chevron.forward")
                        }.font(.subheadline.weight(.semibold)).padding(.horizontal, 4).frame(minHeight: 48)
                    }.accessibilityIdentifier("showDemo")
                    Text(model.text("لا تُستنتج الهوية أو الأمان من صيغة الرقم.", "A number’s format does not establish identity or safety."))
                        .font(.footnote).foregroundStyle(Palette.muted).frame(maxWidth: .infinity, alignment: .center)
                }.padding(20).padding(.bottom, 12)
            }
            .background(Palette.cream).scrollDismissesKeyboard(.interactively)
            .navigationBarHidden(true)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(model.text("تم", "Done")) { inputFocused = false }.frame(minWidth: 44, minHeight: 44)
                }
            }
            .sheet(isPresented: $model.showDemo) { DemoView().environmentObject(model) }
            .sheet(isPresented: $explainContacts, onDismiss: {
                if contactPickerPending && scenePhase == .active { showContactPicker = true }
                contactPickerPending = false
            }) { contactsExplanation }
            .sheet(isPresented: $showContactPicker) {
                SingleNumberPicker { number in
                    showContactPicker = false
                    if let number {
                        model.query = number
                        model.search()
                    }
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase != .active { contactPickerPending = false }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            BrandMark()
            VStack(alignment: .leading, spacing: 1) {
                Text(model.text("رِنْواء", "Rinwaa")).font(.title2.weight(.bold))
                Text(model.text("الأرقام، بوضوح", "Numbers, with clarity")).font(.caption).foregroundStyle(Palette.muted)
            }
            Spacer()
            Button {
                model.invalidateResult()
                model.language = model.language.isArabic ? .english : .arabic
            } label: {
                Text(model.language.isArabic ? "EN" : "عربي").font(.subheadline.weight(.bold))
                    .frame(minWidth: 48, minHeight: 48).background(Palette.card, in: Circle())
            }
            .accessibilityLabel(model.text("التبديل إلى الإنجليزية", "Switch to Arabic"))
            .accessibilityIdentifier("languageToggle")
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 15) {
            Label(model.text("مصمّم للأرقام السعودية", "Made for Saudi numbers"), systemImage: "sparkle")
                .font(.caption.weight(.semibold)).foregroundStyle(Palette.accent)
            Text(model.text("وضوح يبدأ برقم.", "Clarity starts with a number."))
                .font(.largeTitle.weight(.bold)).fixedSize(horizontal: false, vertical: true)
            Text(model.text("اكتب الرقم. راجع صيغته. واعرف ما يمكن للدليل أن يخبرك به.", "Enter a number. Check its format. See what the directory can actually tell you."))
                .font(.subheadline).foregroundStyle(.white.opacity(0.9)).fixedSize(horizontal: false, vertical: true)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { heroBadge("iphone", model.text("على جهازك", "On your device")); heroBadge("person.crop.circle.badge.checkmark", model.text("دون حساب", "No account")) }
                VStack(alignment: .leading, spacing: 10) { heroBadge("iphone", model.text("على جهازك", "On your device")); heroBadge("person.crop.circle.badge.checkmark", model.text("دون حساب", "No account")) }
            }
        }.foregroundStyle(.white).padding(24).frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.teal, in: RoundedRectangle(cornerRadius: 28))
    }

    private func heroBadge(_ icon: String, _ title: String) -> some View {
        Label(title, systemImage: icon).font(.caption.weight(.medium)).padding(.vertical, 7).padding(.horizontal, 11)
            .background(.white.opacity(0.10), in: Capsule())
    }

    private var searchCard: some View {
        Surface {
            Text(model.text("عن أي رقم تبحث؟", "Which number are you checking?")).font(.headline)
            Label(model.text("السعودية · رمز الدولة \u{2066}+966\u{2069}", "Saudi Arabia · country code +966"), systemImage: "globe")
                .font(.caption).foregroundStyle(Palette.muted)
                .accessibilityLabel(model.text("السعودية، رمز الدولة زائد تسعة ستة ستة", "Saudi Arabia, country code plus nine six six"))
            HStack(spacing: 10) {
                TextField("05X XXX XXXX", text: $model.query)
                    .font(.title3.monospacedDigit()).keyboardType(.phonePad).textContentType(.telephoneNumber)
                    .autocorrectionDisabled().textInputAutocapitalization(.never).focused($inputFocused)
                    .environment(\.layoutDirection, .leftToRight).multilineTextAlignment(.leading)
                    .accessibilityLabel(model.text("رقم الهاتف السعودي", "Saudi phone number"))
                    .accessibilityHint(model.text("أدخل رقمًا محليًا أو ابدأ بزائد تسعة ستة ستة", "Enter a national number or start with plus nine six six"))
                    .accessibilityIdentifier("numberInput")
                if !model.query.isEmpty {
                    Button { model.clearSession() } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted).frame(width: 44, height: 44) }
                        .accessibilityLabel(model.text("مسح الرقم", "Clear number")).accessibilityIdentifier("clearNumber")
                }
            }.environment(\.layoutDirection, .leftToRight).padding(.horizontal, 12).frame(minHeight: 60)
                .background(Palette.cream, in: RoundedRectangle(cornerRadius: 15))
            Button {
                inputFocused = false
                model.search()
            } label: { Label(model.text("تحقّق من الرقم", "Check number"), systemImage: "magnifyingglass") }
                .buttonStyle(FilledAction()).accessibilityIdentifier("searchButton")
            Button {
                inputFocused = false
                explainContacts = true
            } label: {
                Label(model.text("اختيار رقم من جهات اتصالي", "Choose a number from my contacts"), systemImage: "person.crop.circle")
                    .font(.subheadline.weight(.medium)).frame(maxWidth: .infinity, minHeight: 48).fixedSize(horizontal: false, vertical: true)
            }.accessibilityIdentifier("chooseContact")
            Label(model.text("نسخة تجريبية · لا يوجد دليل متصل", "Prototype · no directory connected"), systemImage: "info.circle")
                .font(.footnote).foregroundStyle(Palette.amber).fixedSize(horizontal: false, vertical: true).accessibilityIdentifier("prototypeNotice")
        }
    }

    private var welcomeCard: some View {
        Surface {
            InfoRow(symbol: "textformat.123", title: model.text("صيغة واضحة، دون تخمين", "Clear formatting, no guesses"), detail: model.text("ندعم كتابة الأرقام العربية والإنجليزية. لا يوجد حاليًا مصدر معتمد لعرض أسماء المتصلين.", "Arabic and Western digits are supported. No authorized source is connected for caller names."))
        }
    }

    private func resultCard(_ number: SaudiNumber) -> some View {
        Surface {
            Label(model.kindLabel(number.kind), systemImage: "number.circle").font(.headline).accessibilityIdentifier("formatKind")
            Text(number.formattedNational).font(.title.weight(.semibold).monospacedDigit())
                .environment(\.layoutDirection, .leftToRight).frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(number.nationalDigits.map(String.init).joined(separator: " ")).accessibilityIdentifier("formattedNumber")
            if let international = number.formattedInternational {
                Text(international).font(.body.monospacedDigit()).foregroundStyle(Palette.muted)
                    .environment(\.layoutDirection, .leftToRight)
            }
            Divider()
            if number.kind == .shortCode {
                Text(model.text("هذا رقم خدمة محلي قصير. لا نحوله إلى رقم دولي ولا نضيفه إلى التعرّف على المتصل.", "This is a local short service code. It is not converted to an international number or added to caller identification."))
                    .font(.subheadline).accessibilityIdentifier("shortCodeNotice")
            } else {
                Label(model.text("لا تتوفر بيانات هوية", "No identity data available"), systemImage: "person.crop.circle.badge.questionmark").font(.headline)
                    .accessibilityIdentifier("noIdentity")
                Text(model.text("تعرّفنا على صيغة الرقم فقط. لا يوجد دليل معتمد متصل، ولا يمكننا تأكيد الاسم أو نشاط الرقم أو أمان المكالمة.", "Only the number format was recognized. No authorized directory is connected. We cannot confirm a name, whether the number is active, or whether a call is safe."))
                    .font(.subheadline).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
            if let canonical = number.e164 {
                Button {
                    // Explicit user action only; local-only pasteboard item expires after one minute.
                    UIPasteboard.general.setItems([[UIPasteboard.typeAutomatic: canonical]], options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(60)])
                    model.copied = true
                } label: {
                    Label(model.copied ? model.text("نُسخت الصيغة الدولية", "International format copied") : model.text("نسخ الصيغة الدولية", "Copy international format"), systemImage: model.copied ? "checkmark" : "doc.on.doc")
                        .frame(minHeight: 44).font(.subheadline.weight(.semibold))
                }.accessibilityIdentifier("copyNumber")
            }
        }
    }

    private var contactsExplanation: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(systemName: "person.crop.circle.badge.checkmark").font(.largeTitle).foregroundStyle(Palette.teal).accessibilityHidden(true)
                    Text(model.text("رقم واحد، باختيارك", "One number, chosen by you")).font(.largeTitle.weight(.bold))
                    Text(model.text("ستفتح نافذة جهات الاتصال من Apple لاختيار رقم واحد. يستخدم رِنْواء الرقم الذي تختاره فقط في هذه الشاشة.", "Apple’s contact picker will open so you can choose one number. Rinwaa uses only the number you select on this screen."))
                    Text(model.text("لا نطلب قراءة دفتر عناوينك بالكامل، ولا نرفع جهات اتصالك، ولا نضيفها إلى دليل عام أو إعلانات. لا نحفظ الاسم أو الرقم، ويُمسح الرقم من الشاشة عند مغادرة التطبيق.", "We do not request your whole address book, upload contacts, or add them to a public directory or advertising. The name and number are not saved. The number is cleared from the screen when you leave the app."))
                    Button {
                        contactPickerPending = true
                        explainContacts = false
                    } label: { Text(model.text("متابعة لاختيار رقم", "Continue to choose a number")) }.buttonStyle(FilledAction()).accessibilityIdentifier("confirmContactPicker")
                    Button(model.text("سأكتب الرقم بنفسي", "I’ll type the number instead")) { explainContacts = false }
                        .frame(maxWidth: .infinity, minHeight: 48).accessibilityIdentifier("cancelContactPicker")
                }.padding(24)
            }.background(Palette.cream)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(model.text("إغلاق", "Close")) { explainContacts = false }.frame(minHeight: 44) } }
        }.environment(\.layoutDirection, model.language.direction)
    }
}
