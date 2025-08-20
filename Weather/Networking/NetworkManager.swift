//
//  NetworkManager.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

final class NetworkManager<T: Decodable> {
    
    static func getWeatherData(for url: URL, completion: @escaping (Result<T, Error>) -> Void)
    {
        URLSession.shared.dataTask(with: url){ (data , response , error) in
            guard error == nil else{
                print(String(describing: error!))
                completion(.failure(NetworkError.error(err: error!.localizedDescription)))
                return
            }
            
            guard let http = response as? HTTPURLResponse , http.statusCode == 200 else {
                completion(.failure(NetworkError.invalidResponse))
                return
            }
            
            guard let data = data else {
                completion(.failure(NetworkError.invalidData))
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode(T.self, from: data)
                completion(.success(decodedData))
            } catch {
                completion(.failure(NetworkError.decodingError(err: error.localizedDescription)))
            }
            
        }.resume()
    }

}


