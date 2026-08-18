//
//  ContentView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 21/7/26.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthViewModel.self) private var auth
    
    var body: some View {
        Group {
            if auth.isAuthenticated {
                // Si el login es exitoso, carga la app completa con pestañas
                MainTabView()
            } else {
                // Si no, carga la pantalla de Login
                LoginView()
            }
        }
    }
}
