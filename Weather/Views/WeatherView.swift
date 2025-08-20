//
//  WeatherView.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import SwiftUI

struct WeatherView: View {
    @StateObject private var viewModel = WeatherViewModel()
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.5), Color.blue.opacity(0.2)]), 
                               startPoint: .top, 
                               endPoint: .bottom)
                    .ignoresSafeArea()
                
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(2)
                } else if let errorMessage = viewModel.errorMessage {
                    VStack {
                        Text("Error")
                            .font(.title)
                            .foregroundColor(.red)
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding()
                        Button("Retry") {
                            if !viewModel.city.isEmpty {
                                viewModel.fetchWeatherData(for: viewModel.city)
                            } else {
                                viewModel.fetchWeatherData(lat: 33.44, lon: -94.04) // Default coordinates
                            }
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                } else if viewModel.weatherData != nil {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            // Current Weather Section
                            currentWeatherView()
                            
                            // Hourly Forecast Section
                            hourlyForecastView()
                            
                            // Daily Forecast Section
                            dailyForecastView()
                        }
                        .padding()
                    }
                } else {
                    Text("No weather data available")
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle(viewModel.city)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if !searchText.isEmpty {
                            viewModel.city = searchText
                            viewModel.fetchWeatherData(for: searchText)
                            searchText = ""
                        }
                    }) {
                        Image(systemName: "magnifyingglass")
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search for a city")
            .onSubmit(of: .search) {
                if !searchText.isEmpty {
                    viewModel.city = searchText
                    viewModel.fetchWeatherData(for: searchText)
                }
            }
        }
    }
    
    // MARK: - Current Weather View
    private func currentWeatherView() -> some View {
        VStack(alignment: .center, spacing: 10) {
            HStack(alignment: .center, spacing: 20) {
                Image(systemName: viewModel.currentIcon)
                    .font(.system(size: 70))
                    .foregroundColor(.white)
                
                VStack(alignment: .leading) {
                    Text(viewModel.currentTemperature)
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(viewModel.currentDescription)
                        .font(.title2)
                        .foregroundColor(.white)
                }
            }
            
            HStack(spacing: 20) {
                WeatherDataCard(title: "Condition", value: viewModel.currentCondition)
                WeatherDataCard(title: "Humidity", value: "\(viewModel.currentHumidity)%")
                WeatherDataCard(title: "Wind", value: "\(Int(viewModel.currentWindSpeed)) m/s")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color.blue.opacity(0.3))
        )
    }
    
    // MARK: - Hourly Forecast View
    private func hourlyForecastView() -> some View {
        let hourlyForecasts = viewModel.getHourlyForecasts()
        
        return VStack(alignment: .leading, spacing: 10) {
            Text("Hourly Forecast")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 20) {
                    ForEach(hourlyForecasts, id: \.dt) { forecast in
                        VStack(spacing: 10) {
                            // Use the formatTime method from viewModel
                            let time = viewModel.formatTime(forecast.dtTxt)
                            
                            Text(time)
                                .font(.caption)
                                .foregroundColor(.white)
                            
                            Image(systemName: viewModel.getWeatherIcon(for: forecast.weather.first?.icon ?? ""))
                                .font(.title2)
                                .foregroundColor(.yellow)
                            
                            Text(viewModel.formatTemperature(forecast.main.temp))
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.blue.opacity(0.3))
                        )
                        .frame(width: 100)
                    }
                }
            }
        }
    }
    
    // MARK: - Daily Forecast View
    private func dailyForecastView() -> some View {
        let dailyForecasts = viewModel.getDailyForecasts()
        
        return VStack(alignment: .leading, spacing: 10) {
            Text("5-Day Forecast")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            VStack(spacing: 15) {
                ForEach(dailyForecasts.prefix(5), id: \.dt) { forecast in
                    HStack {
                        // Use the formatDate method from viewModel instead of formatting here
                        let formattedDate = viewModel.formatDate(forecast.dtTxt)
                        
                        Text(formattedDate)
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 120, alignment: .leading)
                        
                        Spacer()
                        
                        Image(systemName: viewModel.getWeatherIcon(for: forecast.weather.first?.icon ?? ""))
                            .font(.title3)
                            .foregroundColor(.yellow)
                        
                        Spacer()
                        
                        Text(viewModel.formatTemperature(forecast.main.temp))
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(width: 80, alignment: .trailing)
                    }
                    .padding(.vertical, 5)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.blue.opacity(0.3))
            )
        }
    }
}

// MARK: - Helper Views
struct WeatherDataCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(minWidth: 80)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.white.opacity(0.2))
        )
    }
}

#Preview {
    WeatherView()
}
