//
//  DateFormatter+Helper.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 4/8/26.
//

import Foundation

struct DateHelper {
    static let shared = DateHelper()
    
    // Parsea la fecha que viene de tu BD SQL
    private let sqlFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    // Lo formatea para que el humano lo lea bonito
    private let displayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES") // Español
        formatter.dateStyle = .long // Ej: 3 de agosto de 2026
        formatter.timeStyle = .none
        return formatter
    }()
    
    func formatForDisplay(sqlDateString: String) -> String {
        guard let date = sqlFormatter.date(from: sqlDateString) else {
            return sqlDateString // Si falla, devuelve lo original
        }
        return displayFormatter.string(from: date)
    }
}
