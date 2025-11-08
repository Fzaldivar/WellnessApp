//
//  FavoritesService.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

// MARK: - FavoritesServiceProtocol

protocol FavoritesServiceProtocol: AnyObject {
    func getFavorites() -> Set<String>
    func isFavorite(_ sessionId: String) -> Bool
    func toggleFavorite(_ sessionId: String)
    func addFavorite(_ sessionId: String)
    func removeFavorite(_ sessionId: String)
    var favoritesCount: Int { get }
}

// MARK: - FavoritesService

final class FavoritesService: FavoritesServiceProtocol {
    
    private let userDefaults: UserDefaults
    private let favoritesKey = "wellness_favorites"
    
    private var favoritesCache: Set<String>
    
    var favoritesCount: Int {
        favoritesCache.count
    }
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        
        if let savedFavorites = userDefaults.array(forKey: favoritesKey) as? [String] {
            self.favoritesCache = Set(savedFavorites)
        } else {
            self.favoritesCache = []
        }
    }
    
    func getFavorites() -> Set<String> {
        return favoritesCache
    }
    
    func isFavorite(_ sessionId: String) -> Bool {
        return favoritesCache.contains(sessionId)
    }
    
    func toggleFavorite(_ sessionId: String) {
        if isFavorite(sessionId) {
            removeFavorite(sessionId)
        } else {
            addFavorite(sessionId)
        }
    }
    
    func addFavorite(_ sessionId: String) {
        favoritesCache.insert(sessionId)
        saveFavorites()
    }
    
    func removeFavorite(_ sessionId: String) {
        favoritesCache.remove(sessionId)
        saveFavorites()
    }
    
    private func saveFavorites() {
        let favoritesArray = Array(favoritesCache)
        userDefaults.set(favoritesArray, forKey: favoritesKey)
    }
}
