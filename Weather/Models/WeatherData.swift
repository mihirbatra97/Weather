//
//  WeatherData.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

struct WeatherData: Codable {
    var cod: String
    var message: Double
    var cnt: Int
    var list: [WeatherItem]
    var city: City
    
    static func empty() -> WeatherData {
        return WeatherData(
            cod: "",
            message: 0.0,
            cnt: 0,
            list: [],
            city: City(id: 0, name: "", coord: Coord(lat: 0, lon: 0), country: "", population: 0, timezone: 0, sunrise: 0, sunset: 0)
        )
    }
}
