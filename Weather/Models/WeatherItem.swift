//
//  WeatherItem.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

struct WeatherItem: Codable, Identifiable {
    var dt: Int
    var main: WeatherInfo
    var weather: [Weather]
    var clouds: Clouds
    var wind: Wind
    var visibility: Int
    var pop: Double
    var rain: Rain?
    var sys: Sys
    var dtTxt: String

    enum CodingKeys: String, CodingKey {
        case dt, main, weather, clouds, wind, visibility, pop, rain, sys
        case dtTxt = "dt_txt"
    }
}

extension WeatherItem {
    var id : UUID {
        return UUID()
    }
}
