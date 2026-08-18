//
//  HabitLog.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

struct HabitLogResponse: Codable {
    let isCompleted: Bool
    let log: HabitLog
}

struct HabitLog: Codable, Identifiable {
    let id: Int?
    let habitId: Int
    let logDate: String
    let isCompleted: Bool
}
