//
//  HabitListView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//
import SwiftUI

struct HabitListView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = HabitListViewModel()
    @State private var showAddSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                // Buscador
                HStack {
                    Image(systemName: "magnifyingglass").foregroundColor(.gray)
                    TextField("Buscar hábito...", text: $viewModel.searchText)
                }
                .padding(10)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                
                // Filtros
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(viewModel.availableFilters, id: \.self) { filter in
                            Text(filter)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(viewModel.selectedFilter == filter ? Color.blue : Color(.systemGray6))
                                .foregroundColor(viewModel.selectedFilter == filter ? .white : .primary)
                                .cornerRadius(20)
                                .onTapGesture { viewModel.selectedFilter = filter }
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Lista de Hábitos Reales
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Cargando hábitos...")
                    Spacer()
                } else if viewModel.filteredHabits.isEmpty {
                    Spacer()
                    VStack(spacing: 8) {
                        Image(systemName: "tray")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                        Text("No hay hábitos en la base de datos.")
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            // 👈 AQUÍ: Usamos filteredHabits para que las categorías funcionen
                            ForEach(viewModel.filteredHabits) { habit in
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
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Mis hábitos")
            .navigationBarItems(trailing: Button(action: { showAddSheet = true }) {
                Image(systemName: "plus")
                    .font(.headline)
                    .padding(8)
                    .background(Color.purple.opacity(0.2))
                    .clipShape(Circle())
            })
            .sheet(isPresented: $showAddSheet) {
                AddHabitView {
                    if let userId = auth.currentUser?.id {
                        // 👈 AQUÍ: Corrección del nombre del parámetro (sin el for:)
                        viewModel.fetchHabits(for: userId)                    }
                }
            }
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
}
