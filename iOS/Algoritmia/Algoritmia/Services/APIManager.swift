//
//  APIManager.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 4/8/26.
//
import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
}

enum APIError: Error {
    case invalidURL
    case serverError(String)
    case decodingError
}

class APIManager {
    static let shared = APIManager()
    
    func request<T: Decodable>(endpoint: String, method: HTTPMethod, body: Data? = nil) async throws -> T {
        guard let url = URL(string: Constants.baseURL + endpoint) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let body = body {
            request.httpBody = body
        }
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // 🔥 MODO DETECTIVE: Imprimir lo que devuelve Node.js
        if let jsonString = String(data: data, encoding: .utf8) {
            print("🌍 RESPUESTA DEL SERVIDOR: \(jsonString)")
        }
        
        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError("Error del servidor o credenciales inválidas")
        }
        
        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Error decodificando: \(error)")
            throw APIError.decodingError
        }
    }
}
