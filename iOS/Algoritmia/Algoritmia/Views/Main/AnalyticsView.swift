//
//  AnalyticsView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct AnalyticsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var viewModel = AnalyticsViewModel()
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Gráfico de barras de la semana actual
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Semana actual — 2026").font(.headline)
                            Spacer()
                            Text("\(viewModel.consistencyPercentage)% completado")
                                .font(.caption).bold().foregroundColor(.blue)
                        }
                        
                        HStack(alignment: .bottom, spacing: 14) {
                            let days = ["L", "M", "X", "J", "V", "S", "D"]
                            ForEach(0..<7) { index in
                                VStack {
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(index == 2 ? Color.blue : Color.blue.opacity(0.2))
                                        .frame(height: CGFloat(viewModel.weeklyChartData[index] * 100))
                                    Text(days[index])
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .frame(height: 120, alignment: .bottom)
                        .padding(.top, 10)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
                    
                    // Cuadrícula de Métricas Clave
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        
                        // Consistencia
                        MetricCard(
                            title: "\(viewModel.consistencyPercentage)%",
                            subtitle: "Consistencia",
                            icon: "target",
                            badge: "+\(viewModel.completedTodayCount)",
                            color: .green
                        )
                        
                        // Energía Media
                        MetricCard(
                            title: String(format: "%.1f", viewModel.energyMedia),
                            subtitle: "Energía media",
                            icon: "bolt.fill",
                            badge: "+0.5",
                            color: .blue
                        )
                        
                        // Hábitos Activos
                        MetricCard(
                            title: "\(viewModel.activeHabitsCount)",
                            subtitle: "Hábitos activos",
                            icon: "checkmark.circle",
                            badge: "=",
                            color: .purple
                        )
                        
                        // Puntuación
                        MetricCard(
                            title: viewModel.scoreGrade,
                            subtitle: "Puntuación",
                            icon: "star.fill",
                            badge: "↑",
                            color: .orange
                        )
                    }
                    
                    // Tarjeta de Hábito Destacado
                    if let featured = viewModel.featuredHabit {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("HÁBITO DESTACADO")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.secondary)
                            
                            HStack {
                                Image(systemName: featured.icon)
                                    .font(.title2)
                                    .foregroundColor(Color(hex: featured.colorHex))
                                    .padding(10)
                                    .background(Color(hex: featured.colorHex).opacity(0.15))
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading) {
                                    Text(featured.name).font(.headline)
                                    Text("Cumplimiento activo hoy").font(.subheadline).foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
                    }
                }
                .padding()
            }
            .navigationTitle("Análisis")
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .onAppear {
                if let userId = auth.currentUser?.id {
                    viewModel.fetchAnalytics(for: userId)
                }
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let badge: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon).foregroundColor(color)
                Spacer()
                Text(badge)
                    .font(.caption2)
                    .bold()
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(color.opacity(0.15))
                    .foregroundColor(color)
                    .cornerRadius(8)
            }
            Text(title).font(.title).fontWeight(.bold).foregroundColor(color)
            Text(subtitle).font(.caption).foregroundColor(.secondary)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
    }
}
