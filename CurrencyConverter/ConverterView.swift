import SwiftUI

struct ConverterView: View {
    @State private var converter = Converter()
    @FocusState private var isEditing: Bool

    var body: some View {
        NavigationStack {
            List {
                Section("Amount") {
                    HStack {
                        TextField("Amount", value: $converter.amount, format: .number)
                            .keyboardType(.decimalPad)
                            .focused($isEditing)
                            .accessibilityIdentifier("amount")
                        Picker("Currency", selection: $converter.base) {
                            ForEach(converter.currencies, id: \.self) { Text($0) }
                        }
                        .labelsHidden()
                        .accessibilityIdentifier("currency")
                    }
                }
                switch converter.state {
                case .loading:
                    ProgressView().frame(maxWidth: .infinity)
                case .failed(let message):
                    Section {
                        Text(message)
                        Button("Try again") { Task { await converter.load() } }
                    }
                case .loaded(let rates):
                    Section {
                        ForEach(converter.results(for: rates), id: \.code) { code, amount in
                            LabeledContent {
                                Text(amount, format: .currency(code: code).presentation(.isoCode))
                            } label: {
                                Text(Locale.current.localizedString(forCurrencyCode: code) ?? code)
                            }
                        }
                    } footer: {
                        Text("Reference rates of the European Central Bank from \(rates.date).")
                    }
                }
            }
            .navigationTitle("Currency Converter")
            .refreshable { await converter.load() }
            .task(id: converter.base) { await converter.load() }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isEditing = false }
                }
            }
        }
    }
}

#Preview {
    ConverterView()
}
