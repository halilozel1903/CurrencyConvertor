import Foundation
import Observation

@MainActor
@Observable
final class Converter {
    enum State {
        case loading
        case loaded(Rates)
        case failed(String)
    }

    private(set) var state = State.loading
    var base = "EUR"
    var amount: Double? = 100

    private let service = RateService()

    /// Every currency with rates, for the menu. Stays the same while new rates load.
    private(set) var currencies = ["EUR"]

    func load() async {
        state = .loading
        do {
            let rates = try await service.rates(for: base)
            currencies = sorted(rates.rates.keys + [rates.base])
            state = .loaded(rates)
        } catch is CancellationError {
        } catch let error as URLError where error.code == .cancelled {
            // The user chose another currency, which starts a new request.
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func results(for rates: Rates) -> [(code: String, amount: Double)] {
        sorted(Array(rates.rates.keys)).map { ($0, (amount ?? 0) * (rates.rates[$0] ?? 0)) }
    }

    /// The currencies people look for most come first, the others follow in alphabetical order.
    private func sorted(_ codes: [String]) -> [String] {
        let first = ["USD", "EUR", "GBP", "TRY", "CHF", "JPY", "CAD"]
        return codes.sorted {
            let (a, b) = (first.firstIndex(of: $0) ?? .max, first.firstIndex(of: $1) ?? .max)
            return a == b ? $0 < $1 : a < b
        }
    }
}
