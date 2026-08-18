//
//  Habit.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

struct Habit: Codable, Identifiable {
    let id: Int?
    let userId: Int
    let categoryId: Int
    let name: String
    let icon: String
    let colorHex: String
    let frequency: String
    let reminderTime: String?
    let customDays: String?
    let createdAt: String?
    
    var isCompletedToday: Bool = false
    
    // Subtítulo inteligente
        var displaySubtitle: String {
            if frequency == "Una sola vez", let dateString = customDays {
                return "Para el: \(dateString)"
            }
            if frequency == "Personalizado" {
                if let days = customDays, !days.isEmpty, !days.contains("T") {
                    return "Días: \(days)"
                }
                return "Frecuencia: Personalizado"
            }
            return "Frecuencia: \(frequency)"
        }
    
    // Inteligencia de días (Ahora sabe evaluar fechas exactas)
        var isCompletableToday: Bool {
            if frequency == "Diario" { return true }
            
            if frequency == "Una sola vez", let dateString = customDays {
                // Comparamos si la fecha guardada es exactamente la fecha de hoy
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                let todayString = formatter.string(from: Date())
                return dateString == todayString
            }
            
            if frequency == "Personalizado", let days = customDays {
                let weekday = Calendar.current.component(.weekday, from: Date())
                let dayMap = [1: "D", 2: "L", 3: "M", 4: "X", 5: "J", 6: "V", 7: "S"]
                if let todayString = dayMap[weekday] {
                    return days.contains(todayString)
                }
            }
            
            return true // Semanal
        }
    
    enum CodingKeys: String, CodingKey {
        case id, userId, categoryId, name, icon, colorHex, frequency, reminderTime, customDays, createdAt
    }
}
