//
//  SessionCategory.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import SwiftUI

// MARK: - SessionCategory

enum SessionCategory: String, Codable, CaseIterable {
    case yoga
    case meditation
    case massage
    case fitness
    case mindfulness
    case breathwork
}

// MARK: - Display Properties

extension SessionCategory {
    var displayName: String {
        rawValue.capitalized
    }
    
    var icon: String {
        switch self {
        case .yoga: return "figure.yoga"
        case .meditation: return "brain.head.profile"
        case .massage: return "figure.walk"
        case .fitness: return "figure.run"
        case .mindfulness: return "heart.fill"
        case .breathwork: return "wind"
        }
    }
    
    var color: Color {
        switch self {
        case .yoga: return .purple
        case .meditation: return .blue
        case .massage: return .green
        case .fitness: return .orange
        case .mindfulness: return .pink
        case .breathwork: return .cyan
        }
    }
}
