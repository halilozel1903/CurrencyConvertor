# Currency Converter

[![CI](https://github.com/halilozel1903/CurrencyConvertor/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/CurrencyConvertor/actions/workflows/ci.yml)

![Dollars and euros change hands](currency-converter.png)

Converts an amount from one currency to about 30 others with the latest reference rates. Written in SwiftUI.

| Euro | US dollar |
| :---: | :---: |
| <img src="docs/screenshots/euro.png" width="220" alt="Euro"> | <img src="docs/screenshots/dollar.png" width="220" alt="US dollar"> |

## How it works

- [`RateService.swift`](CurrencyConverter/RateService.swift) reads the rates from [Frankfurter](https://frankfurter.dev), a free API with the reference rates of the European Central Bank. It needs no key.
- [`Converter.swift`](CurrencyConverter/Converter.swift) keeps the amount, the currency and the state: loading, loaded or failed.
- [`ConverterView.swift`](CurrencyConverter/ConverterView.swift) is the screen. Choosing another currency loads its rates, and typing an amount changes the list at once.

The bank publishes new rates on working days, around 16:00 in Central Europe. They are for information, not for trading.

## Build

Open `CurrencyConverter.xcodeproj` in Xcode 27 and run the app on iOS 17 or later. There are no dependencies.
