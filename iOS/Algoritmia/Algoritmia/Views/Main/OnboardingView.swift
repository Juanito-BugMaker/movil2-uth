//
//  OnboardingView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct OnboardingView: View {
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Logo Central
            ZStack {
                Circle()
                    .fill(LinearGradient(colors: [.purple, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 120, height: 120)
                Text("A")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: 8) {
                Text("Algoritmia")
                    .font(.system(size: 36, weight: .bold))
                Text("Hábitos que transforman tu vida")
                    .font(.body)
                    .foregroundColor(.secondary)
            }
            
            // Lista de características
            VStack(alignment: .leading, spacing: 20) {
                FeatureRow(icon: "chart.xyaxis.line", text: "Progreso visual")
                FeatureRow(icon: "bolt.fill", text: "Rachas y recompensas diarias")
            }
            .padding(.top, 40)
            
            Spacer()
            
            // Botón Comenzar
            Button(action: {
                print("Comenzar presionado")
            }) {
                Text("Comenzar ahora →")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(16)
            }
            .padding(.horizontal, 30)
            
            Text("¿Ya tienes cuenta? Iniciar sesión")
                .font(.footnote)
                .foregroundColor(.blue)
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(.teal)
                .font(.title2)
                .frame(width: 30)
            Text(text)
                .font(.subheadline)
        }
    }
}

#Preview {
    OnboardingView()
}
