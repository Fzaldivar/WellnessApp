//
//  DifficultyLevel.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

// MARK: - DifficultyLevel

enum DifficultyLevel: String, Codable {
    case beginner
    case intermediate
    case advanced
}

// MARK: - Display Properties

extension DifficultyLevel {
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .beginner: return "1.circle.fill"
        case .intermediate: return "2.circle.fill"
        case .advanced: return "3.circle.fill"
        }
    }
}
