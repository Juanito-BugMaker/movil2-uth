//
//  AlgoritmiaApp.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 21/7/26.
//

import SwiftUI

@main
struct AlgoritmiaApp: App {
    @State private var authViewModel = AuthViewModel()
    
    init() {
        // Pedimos permiso de notificaciones cuando arranca la app
        NotificationManager.shared.requestAuthorization()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(authViewModel)
        }
    }
}
