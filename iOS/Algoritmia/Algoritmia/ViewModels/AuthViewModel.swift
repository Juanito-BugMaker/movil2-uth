//
//  AuthViewModel.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//
import Foundation

@Observable
class AuthViewModel {
    var isAuthenticated: Bool = false
    var currentUser: User? = nil
    var isLoading: Bool = false
    var errorMessage: String = ""
    
    // Función de Login conectada al servidor Node.js
    func login(email: String, password: String) {
        guard !email.isEmpty, !password.isEmpty else {
            self.errorMessage = "Por favor, ingresa tu correo y contraseña."
            return
        }
        
        self.isLoading = true
        self.errorMessage = ""
        
        // Creamos una tarea asíncrona para llamar a la API
        Task { @MainActor in
            do {
                // Llamada real al servicio de login
                let user = try await AuthService.shared.login(email: email, password: password)
                
                self.currentUser = user
                self.isAuthenticated = true
                self.isLoading = false
                print("✅ Login exitoso en SQL Server para el usuario ID: \(user.id)")
                
            } catch {
                self.isLoading = false
                self.errorMessage = "Correo o contraseña incorrectos."
                print("❌ Error en Login: \(error.localizedDescription)")
            }
        }
    }
    
    // 🔥 NUEVO: Función de Registro conectada a la API
    func register(username: String, email: String, password: String) {
        self.isLoading = true
        self.errorMessage = ""
        
        Task { @MainActor in
            do {
                let newUser = try await AuthService.shared.register(username: username, email: email, password: password)
                
                self.currentUser = newUser
                self.isAuthenticated = true
                self.isLoading = false
                print("✅ Registro e inicio de sesión exitoso para: \(newUser.username)")
            } catch {
                self.isLoading = false // 👈 ¡Súper importante! Desbloquea el botón
                self.errorMessage = "No se pudo crear la cuenta. Intenta con otro correo."
                print("❌ Error en Registro: \(error.localizedDescription)")
            }
        }
    }
    
    func logout() {
        self.isAuthenticated = false
        self.currentUser = nil
        self.errorMessage = ""
    }
    
    // En AuthViewModel.swift
        
    func updateXP(isCompleted: Bool) {
            // 1. Hacemos una copia local del usuario actual
            guard var updatedUser = self.currentUser else { return }
            
            // 2. Calculamos los puntos
            let currentXP = updatedUser.totalXp ?? 0
            let newXP = isCompleted ? currentXP + 10 : max(0, currentXP - 10)
            let newLevel = max(1, (newXP / 100) + 1)
            
            // 3. Modificamos la copia
            updatedUser.totalXp = newXP
            updatedUser.level = newLevel
            
            // 4. 🔥 SOBREESCRIBIMOS EL USUARIO ORIGINAL (Esto obliga a la UI a refrescarse)
            self.currentUser = updatedUser
            
            print("⚡️ XP actualizado localmente a: \(newXP)")
        }
}
