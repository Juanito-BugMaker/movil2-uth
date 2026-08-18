//
//  User.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

struct User: Identifiable, Codable {
    let id: Int
    let username: String
    let email: String
    var level: Int?
    var totalXp: Int?
    var currentStreak: Int?
    var telegramChatId: String? // campo para Telegram
}

