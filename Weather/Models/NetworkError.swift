//
//  NetworkError.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

enum NetworkError: Error {
    case error(err: String)
    case invalidResponse
    case invalidData
    case decodingError(err: String)
}
