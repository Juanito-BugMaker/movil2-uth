//
//  NotificationManager.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 5/8/26.
//

import Foundation
import UserNotifications

// Añadimos NSObject y UNUserNotificationCenterDelegate
class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationManager()
    
    private override init() {
        super.init()
        // Nos asignamos como los controladores principales de las notificaciones
        UNUserNotificationCenter.current().delegate = self
    }
    
    // Solicitar permisos al usuario
    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("🔔 Permisos de notificaciones concedidos.")
            } else if let error = error {
                print("❌ Error en permiso de notificaciones: \(error.localizedDescription)")
            }
        }
    }
    
    //  Mostrar notificación aunque la app esté abierta
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Le decimos a iOS: "Sí, muéstralo como banner y haz que suene"
        completionHandler([.banner, .sound, .badge])
    }
    
    // Programar notificación según hora y días
    func scheduleHabitNotification(habitId: Int, title: String, timeString: String, customDays: String?, frequency: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        guard let date = formatter.date(from: timeString) else { return }
        
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        
        // 1. TAREAS DE UNA SOLA VEZ (Fecha y hora exacta, no se repite)
        if frequency == "Una sola vez", let dateString = customDays {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            if let exactDate = dateFormatter.date(from: dateString) {
                var dateComponents = DateComponents()
                dateComponents.year = calendar.component(.year, from: exactDate)
                dateComponents.month = calendar.component(.month, from: exactDate)
                dateComponents.day = calendar.component(.day, from: exactDate)
                dateComponents.hour = hour
                dateComponents.minute = minute
                
                // 🔥 repeats: false para que solo suene una vez en la vida
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let content = UNMutableNotificationContent()
                content.title = "¡Tarea programada para hoy! 📌"
                content.body = "Tienes pendiente: \(title)"
                content.sound = .default
                
                let request = UNNotificationRequest(identifier: "habit_\(habitId)", content: content, trigger: trigger)
                UNUserNotificationCenter.current().add(request)
            }
        }
        // 2. HÁBITOS PERSONALIZADOS (Se repiten ciertos días)
        else if frequency == "Personalizado", let days = customDays, !days.isEmpty {
            let dayMap: [String: Int] = ["D": 1, "L": 2, "M": 3, "X": 4, "J": 5, "V": 6, "S": 7]
            let selectedDays = days.components(separatedBy: ",")
            
            for dayStr in selectedDays {
                if let weekday = dayMap[dayStr] {
                    var dateComponents = DateComponents()
                    dateComponents.hour = hour
                    dateComponents.minute = minute
                    dateComponents.weekday = weekday
                    
                    let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
                    let content = UNMutableNotificationContent()
                    content.title = "¡Hora de cumplir tu hábito! 🎯"
                    content.body = "Recuerda completar: \(title)"
                    content.sound = .default
                    
                    let request = UNNotificationRequest(identifier: "habit_\(habitId)_\(dayStr)", content: content, trigger: trigger)
                    UNUserNotificationCenter.current().add(request)
                }
            }
        }
        // 3. DIARIOS O SEMANALES (Se repiten todos los días a esa hora)
        else {
            var dateComponents = DateComponents()
            dateComponents.hour = hour
            dateComponents.minute = minute
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            let content = UNMutableNotificationContent()
            content.title = "¡Hora de cumplir tu hábito! 🎯"
            content.body = "Recuerda completar: \(title)"
            content.sound = .default
            
            let request = UNNotificationRequest(identifier: "habit_\(habitId)", content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }
    
    // Cancelar notificación si el hábito se elimina
    func cancelNotification(habitId: Int) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            let identifiers = requests
                .map { $0.identifier }
                .filter { $0.starts(with: "habit_\(habitId)") }
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }
}
