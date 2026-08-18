//
//  MainTabView.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Inicio")
                }
            
            HabitListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Hábitos")
                }
            
            AnalyticsView()
                .tabItem {
                    Image(systemName: "chart.xyaxis.line")
                    Text("Análisis")
                }
            
            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Perfil")
                }
        }
        .tint(.blue) // El color de la pestaña seleccionada
    }
}
