//
//  HabitStateManager.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 5/8/26.
//

import Foundation

struct HabitStateManager {
    static let shared = HabitStateManager()
    
    // Llave diaria (se reinicia a las 00:00 cada día)
    private var todayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "completed_habits_daily_\(formatter.string(from: Date()))"
    }
    
    // Llave semanal (se reinicia automáticamente cada nuevo Lunes / semana del año)
    private var currentWeekKey: String {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: Date())
        let week = calendar.component(.weekOfYear, from: Date())
        return "completed_habits_week_\(year)_\(week)"
    }
    
    func isCompleted(habitId: Int, isWeekly: Bool) -> Bool {
        let key = isWeekly ? currentWeekKey : todayKey
        let ids = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        return ids.contains(habitId)
    }
    
    func markAsCompleted(habitId: Int, isWeekly: Bool) {
        let key = isWeekly ? currentWeekKey : todayKey
        var ids = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        if !ids.contains(habitId) {
            ids.append(habitId)
            UserDefaults.standard.set(ids, forKey: key)
        }
    }
    
    // Función para desmarcar un hábito
        func removeCompletion(habitId: Int, isWeekly: Bool) {
            let key = isWeekly ? currentWeekKey : todayKey
            var ids = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
            
            // Buscamos el hábito y lo borramos de la lista guardada
            if let index = ids.firstIndex(of: habitId) {
                ids.remove(at: index)
                UserDefaults.standard.set(ids, forKey: key)
            }
        }
}
