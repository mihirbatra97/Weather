//
//  City.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

struct City: Codable {
    var id: Int
    var name: String
    var coord: Coord
    var country: String
    var population, timezone, sunrise, sunset: Int
}

struct Coord: Codable {
    var lat, lon: Double
}
