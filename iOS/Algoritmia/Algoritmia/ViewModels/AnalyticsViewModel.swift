//
//  AnalyticsViewModel.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

@Observable
class AnalyticsViewModel {
    var habits: [Habit] = []
    var isLoading: Bool = false
    
    // Métricas calculadas dinámicamente
    var activeHabitsCount: Int {
        habits.count
    }
    
    var completedTodayCount: Int {
        habits.filter { $0.isCompletedToday }.count
    }
    
    var consistencyPercentage: Int {
        guard !habits.isEmpty else { return 0 }
        return Int((Double(completedTodayCount) / Double(habits.count)) * 100)
    }
    
    var energyMedia: Double {
        guard !habits.isEmpty else { return 5.0 }
        return 5.0 + (Double(consistencyPercentage) / 100.0) * 4.0 // Varía entre 5.0 y 9.0
    }
    
    var scoreGrade: String {
        switch consistencyPercentage {
        case 90...100: return "A+"
        case 75..<90: return "A"
        case 50..<75: return "B"
        default: return "C"
        }
    }
    
    // Simulación de gráfico semanal basada en consistencia actual
    var weeklyChartData: [Double] {
        let base = Double(consistencyPercentage) / 100.0
        return [max(0.2, base * 0.7), max(0.3, base * 0.8), base, max(0.4, base * 0.9), max(0.2, base * 0.6), max(0.5, base * 0.85), max(0.1, base * 0.5)]
    }
    
    var featuredHabit: Habit? {
        habits.first(where: { $0.isCompletedToday }) ?? habits.first
    }
    

    func fetchAnalytics(for userId: Int) {
            isLoading = true
            Task { @MainActor in
                do {
                    let fetched = try await HabitService.shared.getHabits(for: userId)
                    self.habits = fetched.map { habit in
                        var modifiedHabit = habit
                        if let hId = habit.id {
                            // 👈 AQUÍ: Agregamos la verificación de si es semanal
                            let isWeekly = habit.frequency == "Semanal"
                            modifiedHabit.isCompletedToday = HabitStateManager.shared.isCompleted(habitId: hId, isWeekly: isWeekly)
                        }
                        return modifiedHabit
                    }
                    self.isLoading = false
                } catch {
                    self.isLoading = false
                }
            }
        }
    
}
