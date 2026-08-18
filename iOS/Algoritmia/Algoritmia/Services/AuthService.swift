//
//  AuthService.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 4/8/26.
//

import Foundation

class AuthService {
    static let shared = AuthService()
    
    // Conecta con POST /api/auth/login
    func login(email: String, password: String) async throws -> User {
        let loginData = ["email": email, "password": password]
        let body = try JSONEncoder().encode(loginData)
        
        // Según tu PDF, la respuesta de login devuelve directamente el User (Status 200)
        let user: User = try await APIManager.shared.request(
            endpoint: "/api/auth/login",
            method: .post,
            body: body
        )
        return user
    }
    
    //  Conecta con POST /api/auth/register
    func register(username: String, email: String, password: String) async throws -> User {
        let registerData = [
            "username": username,
            "email": email,
            "password": password
        ]
        let body = try JSONEncoder().encode(registerData)
        
        // Utilizamos APIManager para mantener la misma URL base y no repetir código
        let newUser: User = try await APIManager.shared.request(
            endpoint: "/api/auth/register",
            method: .post,
            body: body
        )
        return newUser
    }
    
}
