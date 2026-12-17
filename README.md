# Rinwaa · رِنْواء

Rinwaa is an Arabic-first iPhone utility for formatting Saudi phone numbers. Paste a number or select one contact number to see its local and international forms. The parser accepts Western, Arabic-Indic and Persian digits.

## What the result means

The [parser](Core/SaudiNumber.swift) checks the number's structure on the device. It cannot tell who owns a number, whether it is in service or whether a caller is safe. The Call Directory extension has an empty directory. The optional ad preview uses local content.

## Run and test

Open [Rinwaa.xcodeproj](Rinwaa.xcodeproj) in Xcode and choose the **Rinwaa** scheme on an iPhone simulator with iOS 17 or later. No service keys or contact database are required.

Run `swift test` on a Mac for the formatting and validation tests. The numeric examples in the tests are syntax fixtures. Use the Xcode test navigator for the app targets. Validating the contact picker and Call Directory behavior on a physical phone is a separate step.
