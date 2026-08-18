//
//  UserService.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 7/8/26.
//

import Foundation

class UserService {
    static let shared = UserService()
    private init() {}
    
    func updateTelegramChatId(userId: Int, telegramChatId: String) async throws {
        //  URL base (localhost vs 127.0.0.1) sea igual a la que usa en APIManager
        guard let url = URL(string: "http://localhost:3000/api/auth/\(userId)/telegram") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["telegramChatId": telegramChatId]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Verificamos si el servidor devolvió un error (400, 404, 500, etc.)
        if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
            print("❌ El servidor Node.js rechazó la petición con el código: \(httpResponse.statusCode)")
            if let serverMessage = String(data: data, encoding: .utf8) {
                print("⚠️ Mensaje exacto de Node.js: \(serverMessage)")
            }
            throw URLError(.badServerResponse)
        }
    }
}
