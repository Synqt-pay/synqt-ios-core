<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/synqt-logo-negative.svg">
    <img alt="Synqt" src="docs/images/synqt-logo-positive.svg" width="160">
  </picture>
</p>

# SYNQT iOS SDK (models and client)

The SYNQT payins models and client for Swift, with no UI: create a payin, send a payment method, read its status and build the hosted Payment Web App link. The payment sheet that asks the payer for their details is in [synqt-ios-ui](https://github.com/synqt-pay/synqt-ios-ui), which depends on this package and re-exports it as `SynqtSDK`.

It covers SYNQT API version 2 (spec 2.84).

## How the packages fit together

The SYNQT iOS SDK is three packages, so an app includes only what it uses.

| Package | What it holds | Needs | Use it when |
|---|---|---|---|
| **synqt-ios-core** (this package) | The API models and client, and nothing else. No UI. The only package that talks to SYNQT. | Nothing from SYNQT but the API. | You build your own checkout screens, or you only call SYNQT from code, such as a service or a background job. |
| [synqt-ios-ui](https://github.com/synqt-pay/synqt-ios-ui) | The payment sheet, its forms, strings, colours and fonts, and the hosted Payment Web App view. | Core | You want SYNQT to draw the payment sheet. This covers every payment method except CARD. |
| [synqt-ios-card](https://github.com/synqt-pay/synqt-ios-card) | The card fields only: they draw, check and encrypt the card details. | UI (and so Core) | You are PCI DSS compliant, SYNQT has enabled CARD for your merchant account, and you want the sheet to take card payments. |

**Core** is the only package that makes calls to SYNQT, so any app that creates payins or reads their status needs it. It works on its own, with no UI and no card code.

**UI** holds only the payment sheet and requires Core. Swift Package Manager installs Core with it, so you add only `synqt-ios-ui`.

**Card** holds only the card fields and requires UI, and so Core. The UI package keeps the header, order summary, Pay button, errors and next steps; Card draws, checks and encrypts the card details and hands them back encrypted. Swift Package Manager installs UI and Core with it. Use the same release of all three. Card is available on request from SYNQT to PCI DSS compliant merchants. An app without it contains no card code, and neither Core nor UI ever sees a card number.


## Requirements

- iOS 15 or later (the package also builds for macOS 12 so its tests run on a Mac).
- Swift 5.9 or later (Xcode 15+). Every network call is `async`.
- A backend of your own that mints a SYNQT token for each order. The app never holds the merchant's private key or secret key.

## Install

- **Xcode:** **File > Add Package Dependencies**, enter `https://github.com/synqt-pay/synqt-ios-core.git`, choose **Up to Next Minor Version** from `0.1.0`, and add the `SynqtCore` library to your app target.
- **Package.swift:**

```swift
dependencies: [.package(url: "https://github.com/synqt-pay/synqt-ios-core.git", .upToNextMinor(from: "0.1.0"))],
targets: [.target(name: "App", dependencies: [.product(name: "SynqtCore", package: "synqt-ios-core")])]
```

## Use

```swift
import SynqtCore

let payin = try Synqt(.sandbox).payin(token: token, payinID: payinID,
    money: Money(amount: 100, currencyCode: "ZAR"), returnURL: returnURL, callbackURL: callbackURL)
let result = try await payin.create(.capitecPay(.init(account: .init(accountName: "Test Payer", accountNumber: "0000000000"),
    customerName: .init(lastName: "Payer"))))
```

A payment is only paid when your backend's own `GET /payins/{id}` says SUCCESS; nothing the app sees is proof.

## Licence

Apache-2.0, see `LICENSE`.
