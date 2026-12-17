# Rinwaa · رِنْواء

Rinwaa is an Arabic-first iPhone utility for formatting Saudi phone numbers. Paste one number or choose one from a contact. You can switch to English and still enter Arabic-Indic, Persian or Western digits.

Try the test input `٠٥٠١٢٣٤٥٦٧` under **البحث** and tap **تحقّق من الرقم**. The [parser](Core/SaudiNumber.swift) returns `050 123 4567` and `+966 50 123 4567`. The [formatting tests](Tests/CoreTests/SaudiNumberTests.swift) check that both forms parse back to the same number. All examples here are syntax fixtures.

## What the result means

- **لا تتوفر بيانات هوية** means **No identity data available**. The format matches, but no directory is connected. Rinwaa cannot tell who owns a number, whether it is in service or whether a caller is safe.
- Enter `+966 050 123 4567`. The parser rejects the extra zero after `+966` instead of silently changing the number. Remove that zero and check again.
- Try `112` to see a supported short code. It has no international form or copy button.

In the first example, tapping [**نسخ الصيغة الدولية**](App/SearchView.swift) (**Copy international format**) puts `+966501234567` on the local clipboard with a one-minute expiry.

Editing the number or switching languages clears the result. Tap **تحقّق من الرقم** (**Check number**) to see it again. When the [app leaves the active state](App/RinwaaApp.swift), it also clears the input. The language preference persists.

The [contact picker](App/SingleNumberPicker.swift) passes only the selected number to the search screen. The [Call Directory extension](Extension/CallDirectoryHandler.swift) adds no entries. The masked demo and optional ad preview use local content.

## Run and test

Open [Rinwaa.xcodeproj](Rinwaa.xcodeproj) in Xcode and choose the **Rinwaa** scheme on an iPhone simulator with iOS 17 or later. No service keys or contact database are required.

From the repository root on macOS 13 or later with Swift 5.9 or newer, run

```sh
swift test
```

The core suite checks formatting, invalid input and [the empty directory](Tests/CoreTests/PrototypeSafetyTests.swift). For the [interface tests](UITests/RinwaaUITests.swift), use **Product → Test** in Xcode. They cover Arabic layout, digit-by-digit accessibility labels and clearing a search when the app goes into the background.

On Simulator, the [Caller ID tab](App/CallerIDView.swift) should show **يتطلب التحقق جهاز iPhone** (**Verification requires an iPhone**). Checking the system contact picker and Call Directory on a physical phone is a separate step.
