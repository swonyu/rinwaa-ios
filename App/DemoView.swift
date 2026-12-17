import SwiftUI

struct DemoView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    Label(model.text("مثال للواجهة فقط", "Interface example only"), systemImage: "rectangle.dashed")
                        .font(.headline).foregroundStyle(Palette.amber).accessibilityIdentifier("demoBadge")
                    Text(model.text("هكذا قد تظهر المعلومة عندما يكون لها مصدر.", "How a sourced result could look.")).font(.largeTitle.weight(.bold))
                    Surface {
                        HStack(alignment: .top, spacing: 16) {
                            Image(systemName: "storefront").font(.largeTitle).foregroundStyle(Palette.teal).accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 7) {
                                Text(model.text("متجر توضيحي", "Sample business")).font(.title2.weight(.bold))
                                Text(model.text("نشاط خيالي · ليس نتيجة بحث", "Fictional business · not a search result")).font(.subheadline).foregroundStyle(Palette.muted)
                            }
                        }
                        Text("05X XXX XXXX").font(.title2.monospacedDigit()).environment(\.layoutDirection, .leftToRight)
                        Divider()
                        Text(model.text("المصدر: مثال محلي للتصميم", "Source: local design example")).font(.subheadline)
                        Text(model.text("هذا الرقم مقنّع وغير قابل للاتصال. لا تُرسل هذه البطاقة إلى التعرّف على المتصل.", "This masked number cannot be dialed. This card is never sent to caller identification."))
                            .font(.subheadline).foregroundStyle(Palette.muted)
                    }
                    Text(model.text("قبل إضافة أي نتيجة حقيقية، نحتاج مصدرًا مصرحًا، وتاريخ تحقق، وحدود تغطية واضحة، وطريقة فعّالة للتصحيح والحذف.", "A real result will need an authorized source, verification date, clear coverage limits, and a working correction and removal process."))
                        .font(.body).fixedSize(horizontal: false, vertical: true)
                }.padding(24)
            }.background(Palette.cream)
                .navigationTitle(model.text("معاينة", "Preview")).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(model.text("إغلاق", "Close")) { dismiss() }.frame(minHeight: 44).accessibilityIdentifier("closeDemo") } }
        }.environment(\.layoutDirection, model.language.direction)
    }
}
