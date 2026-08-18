//
//  AuthResponse.swift
//  Algoritmia
//
//  Created by Inmer Suazo on 3/8/26.
//

import Foundation

struct AuthResponse: Codable {
    let message: String
    let token: String  // El token de seguridad JWT para mantener la sesión abierta
    let user: User     // Toda la información del usuario que acaba de entrar
}


//Este modelo no tiene Identifiable porque no es una lista que se vaya a
//mostrar en pantalla, es solo el "paquete" de respuesta que enviará el servidor cuando el login sea exitoso.
