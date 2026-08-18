//
//  DashboardView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct DashboardView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = DashboardViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    
                    // Tarjeta de Racha Actual
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Image(systemName: "flame.fill").foregroundColor(.orange)
                            Text("RACHA ACTUAL").font(.caption).fontWeight(.bold).foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("\(auth.currentUser?.currentStreak ?? 0)").font(.system(size: 48, weight: .bold))
                            Text("días").font(.title3).foregroundColor(.secondary).padding(.top, 16)
                            Spacer()
                            
                            // Gráfico de dona
                            ZStack {
                                Circle().stroke(Color.gray.opacity(0.2), lineWidth: 8)
                                Circle().trim(from: 0, to: CGFloat(viewModel.completionPercentage))
                                    .stroke(Color.green, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(Int(viewModel.completionPercentage * 100))%").font(.caption).fontWeight(.bold)
                            }.frame(width: 60, height: 60)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
                    
                    // 🔔 BOTÓN DE PRUEBA: Disparar recordatorio a Telegram / n8n
                    Button(action: {
                        sendTestReminder()
                    }) {
                        HStack {
                            Image(systemName: "bell.badge.fill")
                            Text("Probar Recordatorio Ahora")
                        }
                        .font(.subheadline.bold())
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.orange.opacity(0.15))
                        .foregroundColor(.orange)
                        .cornerRadius(12)
                    }
                    
                    // Sección Hoy
                    HStack {
                        Text("Hoy").font(.title2).fontWeight(.bold)
                        Spacer()
                    }
                    
                    if viewModel.isLoading {
                        ProgressView("Cargando...")
                    } else if viewModel.habits.isEmpty {
                        Text("No tienes hábitos creados.").foregroundColor(.secondary)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(viewModel.habits) { habit in
                                makeCard(for: habit)
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Bienvenido, \(auth.currentUser?.username ?? "Usuario")")
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .onAppear {
                            if let userId = auth.currentUser?.id {
                                // Si la lista está vacía, descarga de internet
                                if viewModel.habits.isEmpty {
                                    viewModel.fetchHabits(for: userId)
                                } else {
                                    // Si ya tiene datos, solo refresca los "checks" al instante
                                    viewModel.refreshLocalState()
                                }
                            }
                        }
        }
    }
    
    // 💡 Método auxiliar simplificado usando displaySubtitle
        @ViewBuilder
        private func makeCard(for habit: Habit) -> some View {
            HabitCardView(
                icon: habit.icon,
                title: habit.name,
                subtitle: habit.displaySubtitle,
                streak: habit.isCompletedToday ? 1 : 0,
                colorHex: habit.colorHex,
                frequency: habit.frequency,
                isCompleted: habit.isCompletedToday,
                isCompletable: habit.isCompletableToday,
                onToggle: {
                    if let userId = auth.currentUser?.id {
                        viewModel.toggleHabit(habit: habit, userId: userId) { isCompleted in
                            auth.updateXP(isCompleted: isCompleted)
                        }
                    }
                }
            )
            // 👇 ESTO ES LO NUEVO: El menú al mantener presionado
            .contextMenu {
                // Desempacamos el ID de forma segura con un "if let"
                if let safeHabitId = habit.id {
                    Button(role: .destructive) {
                        viewModel.deleteHabit(habitId: safeHabitId)
                    } label: {
                        Label("Eliminar Hábito", systemImage: "trash")
                    }
                }
            }
        }
    
    // 🤖 Función para disparar la llamada al endpoint de prueba en Node.js
    private func sendTestReminder() {
        guard let userId = auth.currentUser?.id else {
            print("❌ No hay ID de usuario disponible")
            return
        }
        
        guard let url = URL(string: "http://localhost:3000/api/habits/send-test-reminder") else { return }
        
        let body: [String: Any] = ["userId": userId]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("❌ Error enviando recordatorio de prueba:", error)
                return
            }
            print("🚀 ¡Recordatorio de prueba disparado desde la app para el usuario \(userId)!")
        }.resume()
    }
}
