//
//  HabitService.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 4/8/26.
//
import Foundation

class HabitService {
    static let shared = HabitService()
    
    // Conecta con GET /api/habits/:userId
    func getHabits(for userId: Int) async throws -> [Habit] {
        return try await APIManager.shared.request(
            endpoint: "/api/habits/\(userId)",
            method: .get
        )
    }
    
    // 🔥 ESTA ES LA FUNCIÓN QUE FALTABA 🔥
    // Conecta con POST /api/habits
    func createHabit(habit: Habit) async throws -> Habit {
        let body = try JSONEncoder().encode(habit)
        
        return try await APIManager.shared.request(
            endpoint: "/api/habits",
            method: .post,
            body: body
        )
    }
    
    // Conecta con POST /api/habits/toggle
    func toggleHabit(habitId: Int, userId: Int) async throws -> HabitLogResponse {
        let toggleData = ["habitId": habitId, "userId": userId]
        let body = try JSONEncoder().encode(toggleData)
        
        return try await APIManager.shared.request(
            endpoint: "/api/habits/toggle",
            method: .post,
            body: body
        )
    }
    
    func deleteHabit(habitId: Int) async throws {
            guard let url = URL(string: "http://localhost:3000/api/habits/\(habitId)") else {
                throw URLError(.badURL)
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                throw URLError(.badServerResponse)
            }
        }
    func logHabit(habitId: Int) async throws {
            // Asegúrate de que esta URL coincida con la ruta de tu API en Node.js
            guard let url = URL(string: "http://localhost:3000/api/habits/\(habitId)/log") else {
                throw URLError(.badURL)
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            // Hacemos la petición
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                throw URLError(.badServerResponse)
            }
        }
}
