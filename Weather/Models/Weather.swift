//
//  Weather.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

struct Weather: Codable {
    var id: Int
    var main, description, icon: String
}
