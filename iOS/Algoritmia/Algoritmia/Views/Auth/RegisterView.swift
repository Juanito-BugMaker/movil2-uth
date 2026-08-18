//
//  RegisterView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct RegisterView: View {
    // 👈 1. Inyectamos tu ViewModel aquí para poder usar sus funciones
    @Environment(AuthViewModel.self) private var auth
    
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Crear Cuenta")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                TextField("Nombre de usuario", text: $username)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                
                TextField("Correo electrónico", text: $email)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                
                SecureField("Contraseña", text: $password)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            // 👈 2. Mostramos el mensaje de error si ocurre alguno
            if !auth.errorMessage.isEmpty {
                Text(auth.errorMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: {
                // 👈 3. AHORA SÍ: Llamamos a la función real de tu ViewModel
                auth.register(username: username, email: email, password: password)
            }) {
                // 👈 4. Mostramos el loader si está cargando
                Group {
                    if auth.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Registrarse")
                            .font(.headline)
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.purple)
                .cornerRadius(12)
            }
            .padding(.horizontal)
            // Deshabilitamos el botón para evitar doble clic mientras carga
            .disabled(auth.isLoading || username.isEmpty || email.isEmpty || password.isEmpty)
            
            Spacer()
        }
        .padding()
    }
}

#Preview {
    RegisterView()
        .environment(AuthViewModel()) // Necesario para que el Preview no truene
}
