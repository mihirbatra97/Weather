//
//  Rain.swift
//  Weather
//
//  Created by Mihir Batra on 20/08/25.
//

import Foundation

struct Rain: Codable {
    var threeHour: Double?
    
    enum CodingKeys: String, CodingKey {
        case threeHour = "3h"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        threeHour = try container.decodeIfPresent(Double.self, forKey: .threeHour)
    }
}
