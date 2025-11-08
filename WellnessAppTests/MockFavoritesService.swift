//
//  MockFavoritesService.swift
//  WellnessAppTests
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation
@testable import WellnessApp

final class MockFavoritesService: FavoritesServiceProtocol {
    
    private var favorites: Set<String> = []
    private var toggleCallCount: [String: Int] = [:]
    
    var favoritesCount: Int {
        favorites.count
    }
    
    func getFavorites() -> Set<String> {
        return favorites
    }
    
    func isFavorite(_ sessionId: String) -> Bool {
        return favorites.contains(sessionId)
    }
    
    func toggleFavorite(_ sessionId: String) {
        toggleCallCount[sessionId, default: 0] += 1
        if isFavorite(sessionId) {
            removeFavorite(sessionId)
        } else {
            addFavorite(sessionId)
        }
    }
    
    func addFavorite(_ sessionId: String) {
        favorites.insert(sessionId)
    }
    
    func removeFavorite(_ sessionId: String) {
        favorites.remove(sessionId)
    }
    
    func toggleCount(for sessionId: String) -> Int {
        return toggleCallCount[sessionId, default: 0]
    }
}
