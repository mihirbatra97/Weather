//
//  WeatherViewModel.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation
import SwiftUI
import Combine

class WeatherViewModel: ObservableObject {
    @Published var weatherData: WeatherData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var selectedDay: Int = 0
    @Published var city: String = "New York" // Default city
    
    var cityName: String {
        return weatherData?.city.name ?? city
    }
    
    init() {
        fetchWeatherData(lat: 33.44, lon: -94.04) // Default coordinates from sample response
    }
    
    func fetchWeatherData(lat: Double, lon: Double) {
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: API.getURL(lat: lat, lon: lon)) else {
            DispatchQueue.main.async {
                self.isLoading = false
                self.errorMessage = "Invalid URL"
            }
            return
        }
        
        NetworkManager<WeatherData>.getWeatherData(for: url) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                switch result {
                case .success(let weatherData):
                    self?.weatherData = weatherData
                case .failure(let error):
                    if let networkError = error as? NetworkError {
                        switch networkError {
                        case .error(let err):
                            self?.errorMessage = err
                        case .invalidResponse:
                            self?.errorMessage = "Invalid response from server"
                        case .invalidData:
                            self?.errorMessage = "Invalid data received"
                        case .decodingError(let err):
                            self?.errorMessage = "Failed to process data: \(err)"
                        }
                    } else {
                        self?.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    func fetchWeatherData(for cityName: String) {
        isLoading = true
        errorMessage = nil
        city = cityName
        
        // For simplicity, we'll use hardcoded coordinates for a few cities
        // In a real app, you would use a geocoding service to convert city names to coordinates
        let coordinates: [String: (lat: Double, lon: Double)] = [
            "New York": (40.7128, -74.0060),
            "London": (51.5074, -0.1278),
            "Tokyo": (35.6762, 139.6503),
            "Paris": (48.8566, 2.3522),
            "Sydney": (-33.8688, 151.2093),
            "Los Angeles": (34.0522, -118.2437),
            "Chicago": (41.8781, -87.6298),
            "Berlin": (52.5200, 13.4050),
            "Moscow": (55.7558, 37.6173),
            "Dubai": (25.2048, 55.2708)
        ]
        
        if let cityCoordinates = coordinates[cityName] {
            fetchWeatherData(lat: cityCoordinates.lat, lon: cityCoordinates.lon)
        } else {
            // Default to New York if city not found
            fetchWeatherData(lat: 40.7128, lon: -74.0060)
        }
    }
    
    // MARK: - Helper Methods
    
    func getWeatherIcon(for icon: String) -> String {
        switch icon {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.stars.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n": return "cloud.fill"
        case "04d", "04n": return "cloud.fill"
        case "09d", "09n": return "cloud.rain.fill"
        case "10d": return "cloud.sun.rain.fill"
        case "10n": return "cloud.moon.rain.fill"
        case "11d", "11n": return "cloud.bolt.rain.fill"
        case "13d", "13n": return "snow"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "sun.max.fill"
        }
    }
    
    func formatTemperature(_ temp: Double) -> String {
        return String(format: "%.0f°", temp)
    }
    
    func formatDate(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        guard let date = dateFormatter.date(from: dateString) else {
            return dateString
        }
        
        dateFormatter.dateFormat = "E, MMM d"
        return dateFormatter.string(from: date)
    }
    
    func formatTime(_ dateString: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        guard let date = dateFormatter.date(from: dateString) else {
            return dateString
        }
        
        dateFormatter.dateFormat = "h:mm a"
        return dateFormatter.string(from: date)
    }
    
    // MARK: - Current Weather Data
    
    var currentWeatherItem: WeatherItem? {
        return weatherData?.list.first
    }
    
    var currentTemperature: String {
        guard let temp = currentWeatherItem?.main.temp else { return "--" }
        return formatTemperature(temp)
    }
    
    var currentFeelsLike: String {
        guard let feelsLike = currentWeatherItem?.main.feelsLike else { return "--" }
        return formatTemperature(feelsLike)
    }
    
    var currentCondition: String {
        guard let weather = currentWeatherItem?.weather.first else { return "Unknown" }
        return weather.main
    }
    
    var currentDescription: String {
        guard let weather = currentWeatherItem?.weather.first else { return "Unknown conditions" }
        return weather.description.capitalized
    }
    
    var currentIcon: String {
        guard let icon = currentWeatherItem?.weather.first?.icon else { return "sun.max.fill" }
        return getWeatherIcon(for: icon)
    }
    
    var currentHumidity: Int {
        return currentWeatherItem?.main.humidity ?? 0
    }
    
    var currentWindSpeed: Double {
        return currentWeatherItem?.wind.speed ?? 0
    }
    
    var currentPressure: Int {
        return currentWeatherItem?.main.pressure ?? 0
    }
    
    var currentVisibility: Int {
        return currentWeatherItem?.visibility ?? 0
    }
    
    // MARK: - Forecast Methods
    
    // Get unique days from the forecast
    func getUniqueDays() -> [String] {
        guard let items = weatherData?.list else { return [] }
        
        var uniqueDays = Set<String>()
        var result: [String] = []
        
        for item in items {
            let dateComponents = item.dtTxt.split(separator: " ")
            if dateComponents.count > 0 {
                let dateString = String(dateComponents[0])
                if !uniqueDays.contains(dateString) {
                    uniqueDays.insert(dateString)
                    result.append(dateString)
                    
                    // Limit to 5 days
                    if result.count >= 5 {
                        break
                    }
                }
            }
        }
        
        return result
    }
    
    // Get daily forecast summary for each day
    func getDailyForecasts() -> [WeatherItem] {
        let uniqueDays = getUniqueDays()
        guard let items = weatherData?.list, !uniqueDays.isEmpty else { return [] }
        
        var dailyForecasts: [WeatherItem] = []
        
        for day in uniqueDays {
            // Find items for this day
            let dayItems = items.filter { $0.dtTxt.hasPrefix(day) }
            
            // Find the noon forecast (or closest to it)
            if let noonForecast = findNoonForecast(for: dayItems) {
                dailyForecasts.append(noonForecast)
            } else if let firstItem = dayItems.first {
                dailyForecasts.append(firstItem)
            }
        }
        
        return dailyForecasts
    }
    
    // Find forecast closest to noon for a given day
    private func findNoonForecast(for items: [WeatherItem]) -> WeatherItem? {
        var closestToNoon: WeatherItem? = nil
        var minTimeDiff = Double.infinity
        
        for item in items {
            let timeComponents = item.dtTxt.split(separator: " ")
            if timeComponents.count > 1 {
                let timeString = String(timeComponents[1])
                let hourString = timeString.split(separator: ":")[0]
                if let hour = Double(hourString) {
                    let diff = abs(hour - 12.0) // Difference from noon (12:00)
                    if diff < minTimeDiff {
                        minTimeDiff = diff
                        closestToNoon = item
                    }
                }
            }
        }
        
        return closestToNoon
    }
    
    // Get hourly forecasts for the selected day
    func getHourlyForecasts() -> [WeatherItem] {
        let uniqueDays = getUniqueDays()
        guard let items = weatherData?.list, selectedDay < uniqueDays.count else { return [] }
        
        let selectedDate = uniqueDays[selectedDay]
        return items.filter { $0.dtTxt.hasPrefix(selectedDate) }
    }
    
    // Get min and max temperature for a specific day
    func getMinMaxTemp(for day: String) -> (min: Double, max: Double) {
        guard let items = weatherData?.list else { return (0, 0) }
        
        let dayItems = items.filter { $0.dtTxt.hasPrefix(day) }
        if dayItems.isEmpty { return (0, 0) }
        
        let minTemp = dayItems.min { $0.main.temp < $1.main.temp }?.main.temp ?? 0
        let maxTemp = dayItems.max { $0.main.temp < $1.main.temp }?.main.temp ?? 0
        
        return (minTemp, maxTemp)
    }
    
    // Get weather condition that appears most frequently for a day
    func getMostFrequentCondition(for day: String) -> String {
        guard let items = weatherData?.list else { return "" }
        
        let dayItems = items.filter { $0.dtTxt.hasPrefix(day) }
        if dayItems.isEmpty { return "" }
        
        var conditionCounts: [String: Int] = [:]
        
        for item in dayItems {
            if let weather = item.weather.first {
                let condition = weather.main
                conditionCounts[condition, default: 0] += 1
            }
        }
        
        return conditionCounts.max { $0.value < $1.value }?.key ?? ""
    }
    
    // Get most frequent weather icon for a day
    func getMostFrequentIcon(for day: String) -> String {
        guard let items = weatherData?.list else { return "" }
        
        let dayItems = items.filter { $0.dtTxt.hasPrefix(day) }
        if dayItems.isEmpty { return "" }
        
        var iconCounts: [String: Int] = [:]
        
        for item in dayItems {
            if let weather = item.weather.first {
                let icon = weather.icon
                iconCounts[icon, default: 0] += 1
            }
        }
        
        let mostFrequentIcon = iconCounts.max { $0.value < $1.value }?.key ?? ""
        return getWeatherIcon(for: mostFrequentIcon)
    }
}
