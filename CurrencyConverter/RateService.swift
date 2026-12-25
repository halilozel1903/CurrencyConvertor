import Foundation

/// The rates of one day: how much of each currency you get for one of `base`.
struct Rates: Decodable, Sendable {
    let base: String
    let date: String
    let rates: [String: Double]
}

/// Reads the reference rates of the European Central Bank from frankfurter.dev, which needs no key.
struct RateService: Sendable {
    var session = URLSession.shared

    func rates(for base: String) async throws -> Rates {
        var components = URLComponents(string: "https://api.frankfurter.dev/v1/latest")!
        components.queryItems = [URLQueryItem(name: "base", value: base)]
        let (data, response) = try await session.data(from: components.url!)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return try JSONDecoder().decode(Rates.self, from: data)
    }
}
