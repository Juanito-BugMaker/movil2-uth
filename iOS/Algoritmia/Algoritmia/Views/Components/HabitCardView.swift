//
//  HabitCardView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct HabitCardView: View {
    let icon: String
    let title: String
    let subtitle: String
    let streak: Int
    var colorHex: String = "#A259FF"
    var frequency: String = "Diario" // 👈 Para identificar si es Semanal
    
    var isCompleted: Bool = false
    var isCompletable: Bool = true
    
    var onToggle: (() -> Void)? = nil
    
    var body: some View {
        Button(action: {
            onToggle?()
        }) {
            HStack(spacing: 16) {
                // Icono con color de categoría
                ZStack {
                    Circle()
                        .fill(Color(hex: colorHex).opacity(0.15))
                        .frame(width: 50, height: 50)
                    Image(systemName: icon)
                        .foregroundColor(Color(hex: colorHex))
                        .font(.title2)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(title)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        // 🏷️ INSIGNIA ESPECIAL: Solo para hábitos semanales
                        if frequency == "Semanal" {
                            Text("SEMANAL")
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(6)
                        }
                    }
                    
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Botón Check
                Image(systemName: isCompleted ? "checkmark.circle.fill" : "circle")
                    .resizable()
                    .frame(width: 28, height: 28)
                    .foregroundColor(isCompleted ? .green : (isCompletable ? .gray.opacity(0.3) : .gray.opacity(0.1)))
            }
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isCompleted || !isCompletable)
        .opacity((isCompleted || !isCompletable) ? 0.65 : 1.0)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
