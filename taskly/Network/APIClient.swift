//
//  APIClient.swift
//  taskly
//
//  Created by Cascade on 7/11/2025.
//

import Foundation

class APIClient {
    static let shared = APIClient()
    
    // Backend URL - Change to your Mac's IP address for physical device
    // For simulator: localhost works
    // For physical device: use your Mac's local IP (e.g., 192.168.1.235)
    private let baseURL = "http://localhost:3000/api/v1"
    
    private let session: URLSession
    
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 30
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Generic Request Method
    func request<T: Codable>(
        endpoint: String,
        method: String = "GET",
        body: Encodable? = nil,
        requiresAuth: Bool = false
    ) async throws -> T {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Add authorization header if required
        if requiresAuth {
            if let token = TokenManager.shared.getToken() {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            } else {
                throw NetworkError.unauthorized
            }
        }
        
        // Add body if present
        if let body = body {
            request.httpBody = try JSONEncoder().encode(body)
        }
        
        // Log request
        print("🌐 API Request: \(method) \(endpoint)")
        if let body = body {
            if let jsonData = try? JSONEncoder().encode(body),
               let jsonString = String(data: jsonData, encoding: .utf8) {
                print("📤 Body: \(jsonString)")
            }
        }
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.unknown
            }
            
            print("📥 Response Status: \(httpResponse.statusCode)")
            
            // Log response data
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📥 Response: \(jsonString)")
            }
            
            // Handle different status codes
            switch httpResponse.statusCode {
            case 200...299:
                let decoder = JSONDecoder()
                do {
                    let result = try decoder.decode(T.self, from: data)
                    return result
                } catch {
                    print("❌ Decoding Error: \(error)")
                    if let decodingError = error as? DecodingError {
                        switch decodingError {
                        case .keyNotFound(let key, let context):
                            print("❌ Key '\(key.stringValue)' not found: \(context.debugDescription)")
                        case .typeMismatch(let type, let context):
                            print("❌ Type mismatch for type \(type): \(context.debugDescription)")
                        case .valueNotFound(let type, let context):
                            print("❌ Value not found for type \(type): \(context.debugDescription)")
                        case .dataCorrupted(let context):
                            print("❌ Data corrupted: \(context.debugDescription)")
                        @unknown default:
                            print("❌ Unknown decoding error")
                        }
                    }
                    throw NetworkError.decodingError
                }
            case 401:
                throw NetworkError.unauthorized
            case 400...499:
                // Try to decode error message
                if let errorResponse = try? JSONDecoder().decode(ApiResponse<String>.self, from: data) {
                    throw NetworkError.serverError(errorResponse.message)
                }
                throw NetworkError.serverError("Client error: \(httpResponse.statusCode)")
            case 500...599:
                throw NetworkError.serverError("Server error: \(httpResponse.statusCode)")
            default:
                throw NetworkError.unknown
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            print("❌ Network Error: \(error)")
            throw NetworkError.networkError(error)
        }
    }
}
