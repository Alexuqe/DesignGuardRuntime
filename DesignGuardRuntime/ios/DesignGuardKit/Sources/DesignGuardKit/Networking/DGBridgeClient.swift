import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum DGBridgeClientError: Error {
    case invalidResponse
}

public struct DGBridgeClient: Sendable {
    public let baseURL: URL
    public let urlSession: URLSession

    public init(baseURL: URL, urlSession: URLSession = .shared) {
        self.baseURL = baseURL
        self.urlSession = urlSession
    }

    public func upload(snapshot: DGRuntimeSnapshot, screenshotBase64: String?) async throws {
        let url = baseURL.appendingPathComponent("api/snapshots")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let payload = DGSnapshotUploadPayload(snapshot: snapshot, screenshotBase64: screenshotBase64)
        request.httpBody = try DGJSONExporter.encode(payload)

        let (_, response) = try await urlSession.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200..<300).contains(httpResponse.statusCode)
        else {
            throw DGBridgeClientError.invalidResponse
        }
    }
}

public struct DGSnapshotUploadPayload: Codable, Sendable {
    public let snapshot: DGRuntimeSnapshot
    public let screenshotBase64: String?

    public init(snapshot: DGRuntimeSnapshot, screenshotBase64: String?) {
        self.snapshot = snapshot
        self.screenshotBase64 = screenshotBase64
    }
}
