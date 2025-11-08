//
//  FavoritesServiceTests.swift
//  WellnessAppTests
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import XCTest
@testable import WellnessApp

final class FavoritesServiceTests: XCTestCase {
    
    var sut: FavoritesService!
    var userDefaults: UserDefaults!
    
    override func setUp() {
        super.setUp()
        userDefaults = UserDefaults(suiteName: "TestDefaults")!
        userDefaults.removePersistentDomain(forName: "TestDefaults")
        sut = FavoritesService(userDefaults: userDefaults)
    }
    
    override func tearDown() {
        userDefaults.removePersistentDomain(forName: "TestDefaults")
        sut = nil
        userDefaults = nil
        super.tearDown()
    }
}

// MARK: - Initialization Tests

extension FavoritesServiceTests {
    
    func testInit_LoadsEmptyFavorites() {
        XCTAssertEqual(sut.favoritesCount, 0)
        XCTAssertTrue(sut.getFavorites().isEmpty)
    }
    
    func testInit_LoadsExistingFavorites() {
        userDefaults.set(["1", "2", "3"], forKey: "wellness_favorites")
        
        let newService = FavoritesService(userDefaults: userDefaults)
        
        XCTAssertEqual(newService.favoritesCount, 3)
        XCTAssertTrue(newService.isFavorite("1"))
        XCTAssertTrue(newService.isFavorite("2"))
        XCTAssertTrue(newService.isFavorite("3"))
    }
}

// MARK: - Add Favorite Tests

extension FavoritesServiceTests {
    
    func testAddFavorite_AddsToSet() {
        sut.addFavorite("session-1")
        
        XCTAssertEqual(sut.favoritesCount, 1)
        XCTAssertTrue(sut.isFavorite("session-1"))
    }
    
    func testAddFavorite_PersistsToUserDefaults() {
        sut.addFavorite("session-1")
        
        let saved = userDefaults.array(forKey: "wellness_favorites") as? [String]
        XCTAssertNotNil(saved)
        XCTAssertTrue(saved?.contains("session-1") ?? false)
    }
    
    func testAddFavorite_HandlesMultiple() {
        sut.addFavorite("session-1")
        sut.addFavorite("session-2")
        sut.addFavorite("session-3")
        
        XCTAssertEqual(sut.favoritesCount, 3)
    }
    
    func testAddFavorite_NoDuplicates() {
        sut.addFavorite("session-1")
        sut.addFavorite("session-1")
        
        XCTAssertEqual(sut.favoritesCount, 1)
    }
}

// MARK: - Remove Favorite Tests

extension FavoritesServiceTests {
    
    func testRemoveFavorite_RemovesFromSet() {
        sut.addFavorite("session-1")
        
        sut.removeFavorite("session-1")
        
        XCTAssertEqual(sut.favoritesCount, 0)
        XCTAssertFalse(sut.isFavorite("session-1"))
    }
    
    func testRemoveFavorite_UpdatesUserDefaults() {
        sut.addFavorite("session-1")
        sut.removeFavorite("session-1")
        
        let saved = userDefaults.array(forKey: "wellness_favorites") as? [String]
        XCTAssertTrue(saved?.isEmpty ?? true)
    }
    
    func testRemoveFavorite_NonExistent() {
        sut.removeFavorite("non-existent")
        
        XCTAssertEqual(sut.favoritesCount, 0)
    }
}

// MARK: - Toggle Favorite Tests

extension FavoritesServiceTests {
    
    func testToggleFavorite_AddsWhenNotFavorite() {
        sut.toggleFavorite("session-1")
        
        XCTAssertTrue(sut.isFavorite("session-1"))
        XCTAssertEqual(sut.favoritesCount, 1)
    }
    
    func testToggleFavorite_RemovesWhenFavorite() {
        sut.addFavorite("session-1")
        
        sut.toggleFavorite("session-1")
        
        XCTAssertFalse(sut.isFavorite("session-1"))
        XCTAssertEqual(sut.favoritesCount, 0)
    }
    
    func testToggleFavorite_MultipleToggles() {
        sut.toggleFavorite("session-1")
        XCTAssertTrue(sut.isFavorite("session-1"))
        
        sut.toggleFavorite("session-1")
        XCTAssertFalse(sut.isFavorite("session-1"))
        
        sut.toggleFavorite("session-1")
        XCTAssertTrue(sut.isFavorite("session-1"))
    }
}

// MARK: - IsFavorite Tests

extension FavoritesServiceTests {
    
    func testIsFavorite_ReturnsFalseForNew() {
        XCTAssertFalse(sut.isFavorite("session-1"))
    }
    
    func testIsFavorite_ReturnsTrueForAdded() {
        sut.addFavorite("session-1")
        
        XCTAssertTrue(sut.isFavorite("session-1"))
    }
}

// MARK: - GetFavorites Tests

extension FavoritesServiceTests {
    
    func testGetFavorites_ReturnsEmptySet() {
        let favorites = sut.getFavorites()
        
        XCTAssertTrue(favorites.isEmpty)
    }
    
    func testGetFavorites_ReturnsAllFavorites() {
        sut.addFavorite("session-1")
        sut.addFavorite("session-2")
        
        let favorites = sut.getFavorites()
        
        XCTAssertEqual(favorites.count, 2)
        XCTAssertTrue(favorites.contains("session-1"))
        XCTAssertTrue(favorites.contains("session-2"))
    }
}

// MARK: - Persistence Tests

extension FavoritesServiceTests {
    
    func testPersistence_SurvivesReinitialization() {
        sut.addFavorite("session-1")
        sut.addFavorite("session-2")
        
        let newService = FavoritesService(userDefaults: userDefaults)
        
        XCTAssertEqual(newService.favoritesCount, 2)
        XCTAssertTrue(newService.isFavorite("session-1"))
        XCTAssertTrue(newService.isFavorite("session-2"))
    }
}
