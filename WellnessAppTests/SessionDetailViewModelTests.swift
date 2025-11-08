//
//  SessionDetailViewModelTests.swift
//  WellnessAppTests
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import XCTest
@testable import WellnessApp

@MainActor
final class SessionDetailViewModelTests: XCTestCase {
    
    var sut: SessionDetailViewModel!
    var mockFavoritesService: MockFavoritesService!
    var mockSession: WellnessSession!
    
    override func setUp() {
        super.setUp()
        mockFavoritesService = MockFavoritesService()
        mockSession = createMockSession(id: "1", title: "Test Session")
        sut = SessionDetailViewModel(
            session: mockSession,
            favoritesService: mockFavoritesService
        )
    }
    
    override func tearDown() {
        sut = nil
        mockFavoritesService = nil
        mockSession = nil
        super.tearDown()
    }
}

// MARK: - Initialization Tests

extension SessionDetailViewModelTests {
    
    func testInit_WithNonFavoriteSession() {
        XCTAssertFalse(sut.isFavorite)
    }
    
    func testInit_WithFavoriteSession() {
        mockFavoritesService.addFavorite("1")
        
        let newSut = SessionDetailViewModel(
            session: mockSession,
            favoritesService: mockFavoritesService
        )
        
        XCTAssertTrue(newSut.isFavorite)
    }
    
    func testInit_StoresDependenciesProperly() {
        XCTAssertNotNil(sut)
        XCTAssertFalse(sut.isFavorite)
        XCTAssertTrue(mockSession.id == "1")
    }
}

// MARK: - Toggle Favorite Tests

extension SessionDetailViewModelTests {
    
    func testToggleFavorite_AddsToFavorites() {
        XCTAssertFalse(sut.isFavorite)
        
        sut.toggleFavorite()
        
        XCTAssertTrue(sut.isFavorite)
        XCTAssertTrue(mockFavoritesService.isFavorite("1"))
    }
    
    func testToggleFavorite_RemovesFromFavorites() {
        mockFavoritesService.addFavorite("1")
        sut = SessionDetailViewModel(
            session: mockSession,
            favoritesService: mockFavoritesService
        )
        XCTAssertTrue(sut.isFavorite)
        
        sut.toggleFavorite()
        
        XCTAssertFalse(sut.isFavorite)
        XCTAssertFalse(mockFavoritesService.isFavorite("1"))
    }
    
    func testToggleFavorite_MultipleToggles() {
        XCTAssertFalse(sut.isFavorite)
        
        sut.toggleFavorite()
        XCTAssertTrue(sut.isFavorite)
        
        sut.toggleFavorite()
        XCTAssertFalse(sut.isFavorite)
        
        sut.toggleFavorite()
        XCTAssertTrue(sut.isFavorite)
    }
    
    func testToggleFavorite_CallsFavoritesService() {
        sut.toggleFavorite()
        XCTAssertEqual(mockFavoritesService.toggleCount(for: "1"), 1)
    }
    
    func testToggleFavorite_TogglesCorrectID() {
        mockFavoritesService.addFavorite("2")
        sut.toggleFavorite()
        XCTAssertTrue(mockFavoritesService.isFavorite("1"))
        XCTAssertTrue(mockFavoritesService.isFavorite("2"))
    }
}

// MARK: - IsFavorite State Tests

extension SessionDetailViewModelTests {
    
    func testIsFavorite_UpdatesAfterToggle() {
        let initialState = sut.isFavorite
        
        sut.toggleFavorite()
        
        XCTAssertNotEqual(sut.isFavorite, initialState)
    }
    
    func testIsFavorite_ReflectsServiceState() {
        mockFavoritesService.addFavorite("1")
        XCTAssertTrue(mockFavoritesService.isFavorite("1"))
        
        sut.toggleFavorite()
        XCTAssertFalse(sut.isFavorite)
    }
    
    func testIsFavorite_SyncsWithExternalChanges() {
        mockFavoritesService.addFavorite("1")
        sut = SessionDetailViewModel(session: mockSession, favoritesService: mockFavoritesService)
        XCTAssertTrue(sut.isFavorite)
        mockFavoritesService.removeFavorite("1")
        sut.toggleFavorite()
        XCTAssertTrue(sut.isFavorite)
    }
    
    func testIsFavorite_RemainsConsistentAfterMultipleOperations() {
        XCTAssertFalse(sut.isFavorite)
        sut.toggleFavorite()
        XCTAssertTrue(sut.isFavorite)
        sut.toggleFavorite()
        XCTAssertFalse(sut.isFavorite)
        sut.toggleFavorite()
        XCTAssertTrue(sut.isFavorite)
    }
}

// MARK: - Helper Methods

extension SessionDetailViewModelTests {
    
    private func createMockSession(
        id: String,
        title: String,
        category: SessionCategory = .yoga,
        duration: Int = 45,
        rating: Double = 4.8,
        imageUrl: String = "https://example.com/image.jpg",
        description: String = "Test description",
        instructor: String = "Test Instructor",
        date: Date = Date(),
        difficulty: DifficultyLevel = .intermediate
    ) -> WellnessSession {
        WellnessSession(
            id: id,
            title: title,
            category: category,
            duration: duration,
            rating: rating,
            imageUrl: imageUrl,
            description: description,
            instructor: instructor,
            date: date,
            difficulty: difficulty
        )
    }
}
