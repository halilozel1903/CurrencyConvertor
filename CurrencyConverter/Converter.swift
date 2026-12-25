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
            currencies = (rates.rates.keys + [rates.base]).sorted()
            state = .loaded(rates)
        } catch is CancellationError {
        } catch let error as URLError where error.code == .cancelled {
            // The user chose another currency, which starts a new request.
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    /// The lines of the list: the currencies people look for most come first.
    func results(for rates: Rates) -> [(code: String, amount: Double)] {
        let first = ["USD", "EUR", "GBP", "TRY", "CHF", "JPY", "CAD"]
        let codes = rates.rates.keys.sorted {
            let (a, b) = (first.firstIndex(of: $0) ?? .max, first.firstIndex(of: $1) ?? .max)
            return a == b ? $0 < $1 : a < b
        }
        return codes.map { ($0, (amount ?? 0) * (rates.rates[$0] ?? 0)) }
    }
}
