//
//  DashboardViewModel.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation
import SwiftUI // 👈 ¡ESTA ES LA LÍNEA MÁGICA QUE FALTABA!

@Observable
class DashboardViewModel {
    var habits: [Habit] = []
    var isLoading: Bool = false
    var currentStreak: Int = 12
    
    var completedCount: Int { habits.filter { $0.isCompletedToday }.count }
    
    var completionPercentage: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedCount) / Double(habits.count)
    }
    
    func fetchHabits(for userId: Int) {
        isLoading = true
        Task { @MainActor in
            do {
                let fetched = try await HabitService.shared.getHabits(for: userId)
                
                self.habits = fetched.map { habit in
                    var modified = habit
                    if let hId = habit.id {
                        let isWeekly = habit.frequency == "Semanal"
                        modified.isCompletedToday = HabitStateManager.shared.isCompleted(habitId: hId, isWeekly: isWeekly)
                    }
                    return modified
                }
                self.isLoading = false
            } catch {
                self.isLoading = false
            }
        }
    }
    
    func toggleHabit(habit: Habit, userId: Int, completion: @escaping (Bool) -> Void) {
            Task { @MainActor in
                do {
                    let _ = try await HabitService.shared.toggleHabit(habitId: habit.id!, userId: userId)
                    
                    if let index = self.habits.firstIndex(where: { $0.id == habit.id }) {
                        // Cambiamos el estado (si estaba incompleto lo marca, si no, lo desmarca)
                        let newState = !self.habits[index].isCompletedToday
                        self.habits[index].isCompletedToday = newState
                        
                        // 🔥 NUEVO: Guardar/Borrar en la memoria del teléfono (HabitStateManager)
                        let isWeekly = habit.frequency == "Semanal"
                        if newState {
                            // Si lo marcó como completado, lo guardamos
                            HabitStateManager.shared.markAsCompleted(habitId: habit.id!, isWeekly: isWeekly)
                        } else {
                            // Si lo desmarcó (le quitó el check), lo removemos de la memoria
                            HabitStateManager.shared.removeCompletion(habitId: habit.id!, isWeekly: isWeekly)
                        }
                        
                        // 🚀 AQUÍ LE AVISAMOS AL AUTH QUE SUME O RESTE LOS PUNTOS
                        completion(newState)
                    }
                } catch {
                    print("❌ Error en backend al marcar hábito: \(error.localizedDescription)")
                }
            }
        }
    
    // 🔥 NUEVO: Función para eliminar un hábito
    func deleteHabit(habitId: Int) {
        Task { @MainActor in
            do {
                // 1. Lo borramos en el servidor Node.js
                try await HabitService.shared.deleteHabit(habitId: habitId)
                
                // 2. Lo borramos de la lista visual de SwiftUI con una animación
                withAnimation {
                    self.habits.removeAll { $0.id == habitId }
                }
            } catch {
                print("❌ Error eliminando el hábito: \(error)")
            }
        }
    }
    // 🔥 NUEVO: Sincroniza visualmente los checks con la memoria del teléfono
        func refreshLocalState() {
            for i in 0..<habits.count {
                if let hId = habits[i].id {
                    let isWeekly = habits[i].frequency == "Semanal"
                    self.habits[i].isCompletedToday = HabitStateManager.shared.isCompleted(habitId: hId, isWeekly: isWeekly)
                }
            }
        }
}
