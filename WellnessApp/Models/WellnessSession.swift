//
//  WellnessSession.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

// MARK: - WellnessSession

struct WellnessSession: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let category: SessionCategory
    let duration: Int
    let rating: Double
    let imageUrl: String
    let description: String
    let instructor: String
    let date: Date
    let difficulty: DifficultyLevel
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case category
        case duration
        case rating
        case imageUrl = "image_url"
        case description
        case instructor
        case date
        case difficulty
    }
}

// MARK: - Computed Properties

extension WellnessSession {
    var formattedDuration: String {
        if duration < 60 {
            return "\(duration) min"
        } else {
            let hours = duration / 60
            let minutes = duration % 60
            if minutes == 0 {
                return "\(hours)h"
            }
            return "\(hours)h \(minutes)min"
        }
    }
    
    var formattedRating: String {
        String(format: "%.1f", rating)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
