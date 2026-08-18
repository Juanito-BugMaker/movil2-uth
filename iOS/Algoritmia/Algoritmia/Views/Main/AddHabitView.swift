//
//  AddHabitView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 5/8/26.
//

import SwiftUI

struct AddHabitView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AuthViewModel.self) private var auth
    
    @State private var name: String = ""
    @State private var selectedCategory: Int = 1
    @State private var selectedIcon: String = "brain.head.profile"
    @State private var selectedColor: String = "#A259FF"
    
    @State private var enableReminder: Bool = false
    @State private var reminderDate: Date = Date()
    
    @State private var targetDate: Date = Date() // 👈 Estado para la fecha única
    
    // Frecuencia y Días
    @State private var frequency: String = "Diario"
    @State private var selectedDays: Set<String> = []
    let frequencies = ["Diario", "Semanal", "Personalizado", "Una sola vez"] // 👈 Opción añadida
    let weekDays = ["L", "M", "X", "J", "V", "S", "D"]
    
    @State private var isLoading: Bool = false
    @State private var errorMessage: String = ""
    var onHabitCreated: () -> Void
    
    let icons = ["brain.head.profile", "figure.run", "book.closed", "drop.fill", "chevron.left.forwardslash.chevron.right", "bolt.fill"]
    let colors = ["#A259FF", "#34C759", "#007AFF", "#FF9500", "#FF3B30", "#32ADE6"]
    let categories = [(1, "Salud"), (2, "Mente"), (3, "Trabajo"), (4, "Código")]
    

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Nombre del hábito")) {
                    TextField("Ej. Meditación matutina", text: $name)
                }
                
                // 👇 CAMBIO 2: UI Dinámica para Frecuencia
                Section(header: Text("Frecuencia")) {
                    Picker("Frecuencia", selection: $frequency) {
                        ForEach(frequencies, id: \.self) { freq in
                            Text(freq).tag(freq)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    // UI DINÁMICA: Solo aparece si elige "Personalizado"
                    if frequency == "Personalizado" {
                        HStack(spacing: 8) {
                            ForEach(weekDays, id: \.self) { day in
                                Text(day)
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(selectedDays.contains(day) ? .white : .primary)
                                    .frame(width: 35, height: 35)
                                    .background(selectedDays.contains(day) ? Color.blue : Color(.systemGray5))
                                    .clipShape(Circle())
                                    .onTapGesture {
                                        if selectedDays.contains(day) { selectedDays.remove(day) }
                                        else { selectedDays.insert(day) }
                                    }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 4)
                    }
                    
                    // 🔥 NUEVO: UI DINÁMICA: Si es "Una sola vez", mostramos el calendario
                    if frequency == "Una sola vez" {
                        DatePicker("Fecha de la tarea", selection: $targetDate, displayedComponents: .date)
                    }
                }
                
                Section(header: Text("Categoría")) {
                    Picker("Categoría", selection: $selectedCategory) {
                        ForEach(categories, id: \.0) { cat in
                            Text(cat.1).tag(cat.0)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Section(header: Text("Icono")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
                        ForEach(icons, id: \.self) { icon in
                            Image(systemName: icon)
                                .font(.title2)
                                .padding(8)
                                .background(selectedIcon == icon ? Color.purple.opacity(0.2) : Color.clear)
                                .clipShape(Circle())
                                .onTapGesture { selectedIcon = icon }
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                Section(header: Text("Recordatorio")) {
                    Toggle("Activar recordatorio", isOn: $enableReminder)
                    
                    if enableReminder {
                        DatePicker("Hora", selection: $reminderDate, displayedComponents: .hourAndMinute)
                    }
                }
                
                Section(header: Text("Color")) {
                    HStack {
                        ForEach(colors, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 32, height: 32)
                                .overlay(Circle().stroke(Color.black, lineWidth: selectedColor == hex ? 2 : 0))
                                .onTapGesture { selectedColor = hex }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Nuevo hábito")
            .navigationBarItems(
                leading: Button("Cancelar") { dismiss() },
                trailing: Button("Guardar") { saveHabit() }.bold()
            )
        }
    }
    
    private func saveHabit() {
        guard let userId = auth.currentUser?.id, !name.isEmpty else { return }
        
        // 👇 CAMBIO 3: Lógica para empaquetar la fecha o los días personalizados
        let customDaysString: String? = {
            if frequency == "Personalizado" {
                return selectedDays.joined(separator: ",")
            } else if frequency == "Una sola vez" {
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd"
                return formatter.string(from: targetDate) // 👈 Empaquetamos la fecha aquí
            }
            return nil
        }()
        
        // 🔥 Usamos 'let' para que sea inmutable y Swift lo acepte en el Task
        let reminderTimeString: String?
        if enableReminder {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm:ss"
            reminderTimeString = formatter.string(from: reminderDate)
        } else {
            reminderTimeString = nil
        }
        
        isLoading = true
        let newHabit = Habit(
            id: nil, userId: userId, categoryId: selectedCategory, name: name,
            icon: selectedIcon, colorHex: selectedColor, frequency: frequency,
            reminderTime: reminderTimeString, customDays: customDaysString, createdAt: nil
        )
        
        Task { @MainActor in
            do {
                let createdHabit = try await HabitService.shared.createHabit(habit: newHabit)
                
                // 🔥 Programamos la notificación en el iPhone
                if let hId = createdHabit.id, let time = reminderTimeString {
                    NotificationManager.shared.scheduleHabitNotification(
                        habitId: hId,
                        title: name,
                        timeString: time,
                        customDays: customDaysString,
                        frequency: frequency
                    )
                }
                
                isLoading = false
                onHabitCreated()
                dismiss()
            } catch {
                isLoading = false
                print("❌ Error al guardar hábito: \(error.localizedDescription)")
            }
        }
    }
}
