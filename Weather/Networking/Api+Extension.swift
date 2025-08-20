//
//  Api+Extension.swift
//  Weather
//
//  Created by Mihir Batra on 19/08/25.
//
import Foundation

extension API {
    static let baseURL = URL(string: "https://api.openweathermap.org/data/2.5/")
    
    static func getURL(lat: Double, lon: Double) -> String {
        return "\(baseURL!)forecast?lat=\(lat)&lon=\(lon)&appid=\(API.openWeatherMapApiKey)&units=metric"
    }
    
}
