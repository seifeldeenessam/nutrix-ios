//
//  APIClient.swift
//  Nutrix
//
//  Ports apps/mobile/src/lib/api.ts. Talks to the backend over HTTP,
//  attaching the bearer token from AuthStore.shared and surfacing the
//  server's error message on non-2xx responses.
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case delete = "DELETE"
}

struct APIError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

private struct APIErrorEnvelope: Decodable {
    struct Inner: Decodable { let message: String }
    let error: Inner?
    let message: String?
}

enum api {
    static let baseURL = URL(string: ProcessInfo.processInfo.environment["API_URL"] ?? "https://nutrix-api-staging.up.railway.app")!

    private static let encoder: JSONEncoder = JSONEncoder()
    private static let decoder: JSONDecoder = JSONDecoder()

    private static func request<T: Decodable>(_ method: HTTPMethod, _ path: String, body: Encodable? = nil) async throws -> T {
        // `appendingPathComponent` percent-encodes "?", which breaks query-string paths like "/diary?date=...".
        guard let url = URL(string: path, relativeTo: baseURL) else {
            throw APIError(message: "Invalid path: \(path)")
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method.rawValue
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let token = AuthStore.shared.access {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.httpBody = try encoder.encode(body)
        }

        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError(message: "Invalid response")
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let envelope = try? decoder.decode(APIErrorEnvelope.self, from: data)
            let message = envelope?.error?.message ?? envelope?.message ?? HTTPURLResponse.localizedString(forStatusCode: httpResponse.statusCode)
            throw APIError(message: message)
        }

        return try decoder.decode(T.self, from: data)
    }

    static func get<T: Decodable>(_ path: String) async throws -> T {
        try await request(.get, path)
    }

    static func post<T: Decodable>(_ path: String, _ body: Encodable? = nil) async throws -> T {
        try await request(.post, path, body: body)
    }

    static func patch<T: Decodable>(_ path: String, _ body: Encodable? = nil) async throws -> T {
        try await request(.patch, path, body: body)
    }

    static func delete<T: Decodable>(_ path: String) async throws -> T {
        try await request(.delete, path)
    }
}
