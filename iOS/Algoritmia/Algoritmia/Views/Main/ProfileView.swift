//
//  ProfileView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//
import SwiftUI

struct ProfileView: View {
    @Environment(AuthViewModel.self) private var auth
    
    // Estados para el formulario de Telegram
    @State private var telegramChatIdInput: String = ""
    @State private var isSaving: Bool = false
    @State private var statusMessage: String = ""
    @State private var isEditing: Bool = false // 👈 Nuevo estado para controlar el modo edición
    
    // 👈 Computed property para saber si ya tiene un ID guardado
    var hasSavedId: Bool {
        if let id = auth.currentUser?.telegramChatId, !id.isEmpty {
            return true
        }
        return false
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // --- 1. Cabecera con datos del usuario logueado ---
                    HStack(spacing: 16) {
                        ZStack {
                            Circle().fill(Color.blue).frame(width: 70, height: 70)
                            Text(auth.currentUser?.username.prefix(1).uppercased() ?? "U")
                                .font(.title)
                                .bold()
                                .foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(auth.currentUser?.username ?? "Usuario")
                                .font(.title2).fontWeight(.bold)
                            Text(auth.currentUser?.email ?? "correo@ejemplo.com")
                                .font(.subheadline).foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .padding()
                    
                    // --- 2. Nivel y XP ---
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "bolt.fill").foregroundColor(.orange)
                            Text("Nivel \(auth.currentUser?.level ?? 1) • Experto").font(.headline)
                            Spacer()
                            Text("\(auth.currentUser?.totalXp ?? 0) XP").font(.caption).bold().foregroundColor(.secondary)
                        }
                        ProgressView(value: Double((auth.currentUser?.totalXp ?? 0) % 100), total: 100.0)
                            .tint(.green)
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    
                    // --- 3. SECCIÓN: Notificaciones de Telegram ---
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Image(systemName: "paperplane.fill").foregroundColor(.blue)
                            Text("Notificaciones 🤖").font(.headline)
                        }
                        
                        // Instrucciones de 2 pasos 👈
                        VStack(alignment: .leading, spacing: 12) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Paso 1: Obtén tu ID numérico")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Button(action: {
                                    if let url = URL(string: "https://t.me/userinfobot") { UIApplication.shared.open(url) }
                                }) {
                                    Text("🆔 Abrir @userinfobot")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.blue)
                                }
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Paso 2: Permite que el bot te escriba")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Button(action: {
                                    if let url = URL(string: "https://t.me/algoritmia_inmer_bot") { UIApplication.shared.open(url) }
                                }) {
                                    Text("🤖 Iniciar @algoritmia_inmer_bot")
                                        .font(.subheadline.bold())
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                        
                        // Input field
                        HStack {
                            Image(systemName: "number").foregroundColor(.gray)
                            TextField("Ingresa tu Chat ID", text: $telegramChatIdInput)
                                .keyboardType(.numberPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .disabled(hasSavedId && !isEditing) // 👈 Bloquea si ya hay ID y no estamos editando
                                .foregroundColor((hasSavedId && !isEditing) ? .gray : .primary)
                        }
                        
                        // Lógica de Botones: Editar vs Guardar 👈
                        if hasSavedId && !isEditing {
                            Button(action: {
                                isEditing = true // Activamos modo edición
                                statusMessage = ""
                            }) {
                                HStack {
                                    Image(systemName: "pencil")
                                    Text("Editar ID de Telegram")
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(12)
                            }
                        } else {
                            Button(action: saveTelegramId) {
                                HStack {
                                    if isSaving {
                                        ProgressView().tint(.white)
                                    } else {
                                        Image(systemName: "checkmark.circle.fill")
                                        Text(hasSavedId ? "Actualizar ID" : "Guardar ID de Telegram")
                                    }
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(telegramChatIdInput.isEmpty ? Color.gray : Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                            }
                            .disabled(telegramChatIdInput.isEmpty || isSaving)
                        }
                        
                        if !statusMessage.isEmpty {
                            Text(statusMessage)
                                .font(.footnote)
                                .foregroundColor(statusMessage.contains("✅") ? .green : .red)
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    
                    // --- 4. Botón Cerrar Sesión ---
                    Button(action: {
                        auth.logout()
                    }) {
                        HStack {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Cerrar Sesión")
                        }
                        .font(.headline)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(12)
                    }
                    .padding(.top, 10)
                }
                .padding()
            }
            .navigationTitle("Perfil")
            .background(Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all))
            .onAppear {
                if let currentId = auth.currentUser?.telegramChatId {
                    telegramChatIdInput = currentId
                }
            }
        }
    }
    
    private func saveTelegramId() {
        guard let userId = auth.currentUser?.id else { return }
        
        isSaving = true
        statusMessage = ""
        
        Task { @MainActor in
            do {
                try await UserService.shared.updateTelegramChatId(userId: userId, telegramChatId: telegramChatIdInput)
                
                auth.currentUser?.telegramChatId = telegramChatIdInput
                
                isSaving = false
                isEditing = false // 👈 Al guardar, salimos del modo edición
                statusMessage = "✅ Guardado correctamente"
            } catch {
                isSaving = false
                statusMessage = "❌ Error al guardar. Intenta de nuevo."
                print("Error guardando Telegram ID: \(error.localizedDescription)")
            }
        }
    }
}
