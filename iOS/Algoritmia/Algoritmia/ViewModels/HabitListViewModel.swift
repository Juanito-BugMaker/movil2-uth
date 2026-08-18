//
//  HabitListViewModel.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

@Observable
class HabitListViewModel {
    var habits: [Habit] = []
    var searchText: String = ""
    var selectedFilter: String = "Todos"
    var isLoading: Bool = false
    
    let availableFilters = ["Todos", "Salud", "Mente", "Trabajo", "Código"]
    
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
            guard let habitId = habit.id, !habit.isCompletedToday else { return }
            
            let isWeekly = habit.frequency == "Semanal"
            
            if let index = habits.firstIndex(where: { $0.id == habitId }) {
                habits[index].isCompletedToday = true
            }
            
            HabitStateManager.shared.markAsCompleted(habitId: habitId, isWeekly: isWeekly)
            
            Task { @MainActor in
                do {
                    let response = try await HabitService.shared.toggleHabit(habitId: habitId, userId: userId)
                    completion(response.isCompleted)
                } catch {
                    print("❌ Error en toggle: \(error.localizedDescription)")
                }
            }
        }
    

    
    var filteredHabits: [Habit] {
        var result = habits
        if selectedFilter != "Todos" {
            let catMap = ["Salud": 1, "Mente": 2, "Trabajo": 3, "Código": 4]
            if let catId = catMap[selectedFilter] {
                result = result.filter { $0.categoryId == catId }
            }
        }
        if !searchText.isEmpty {
            result = result.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
        return result
    }
    
    // Sincroniza visualmente los checks con la memoria del teléfono
        func refreshLocalState() {
            for i in 0..<habits.count {
                if let hId = habits[i].id {
                    let isWeekly = habits[i].frequency == "Semanal"
                    self.habits[i].isCompletedToday = HabitStateManager.shared.isCompleted(habitId: hId, isWeekly: isWeekly)
                }
            }
        }
}
