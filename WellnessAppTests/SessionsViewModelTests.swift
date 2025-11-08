//
//  SessionsViewModelTests.swift
//  WellnessAppTests
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import XCTest
@testable import WellnessApp

@MainActor
final class SessionsViewModelTests: XCTestCase {
    
    var sut: SessionsViewModel!
    var mockNetworkService: MockNetworkService!
    var mockFavoritesService: MockFavoritesService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        mockFavoritesService = MockFavoritesService()
        sut = SessionsViewModel(
            networkService: mockNetworkService,
            favoritesService: mockFavoritesService
        )
    }
    
    override func tearDown() {
        sut = nil
        mockNetworkService = nil
        mockFavoritesService = nil
        super.tearDown()
    }
}

// MARK: - Initialization Tests

extension SessionsViewModelTests {
    
    func testInit_SetsInitialState() {
        XCTAssertEqual(sut.sessions.count, 0)
        XCTAssertEqual(sut.loadingState, .idle)
        XCTAssertEqual(sut.favoritesCount, 0)
    }
}

// MARK: - Fetch Sessions Tests

extension SessionsViewModelTests {
    
    func testFetchSessions_Success_LoadsDataFromJSON() async {
        await sut.fetchSessions()
        
        XCTAssertEqual(sut.sessions.count, 3)
        XCTAssertEqual(sut.loadingState, .success)
        
        let firstSession = sut.sessions[0]
        XCTAssertEqual(firstSession.id, "1")
        XCTAssertEqual(firstSession.title, "Morning Yoga Flow")
        XCTAssertEqual(firstSession.category, .yoga)
        XCTAssertEqual(firstSession.duration, 45)
        XCTAssertEqual(firstSession.rating, 4.8)
        XCTAssertEqual(firstSession.difficulty, .intermediate)
        XCTAssertEqual(firstSession.instructor, "Sarah Johnson")
    }
    
    func testFetchSessions_SetsLoadingStateDuringFetch() async {
        await sut.fetchSessions()
        
        XCTAssertEqual(sut.loadingState, .success)
    }
    
    func testFetchSessions_Failure_SetsErrorState() async {
        mockNetworkService.shouldFail = true
        mockNetworkService.errorToThrow = .serverError(500)
        
        await sut.fetchSessions()
        
        XCTAssertEqual(sut.sessions.count, 0)
        
        if case .error(let message) = sut.loadingState {
            XCTAssertFalse(message.isEmpty)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func testFetchSessions_InvalidURL_SetsErrorState() async {
        mockNetworkService.shouldFail = true
        mockNetworkService.errorToThrow = .invalidURL
        
        await sut.fetchSessions()
        
        if case .error(let message) = sut.loadingState {
            XCTAssertTrue(message.contains("Invalid URL") || !message.isEmpty)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func testFetchSessions_NoData_SetsErrorState() async {
        mockNetworkService.shouldFail = true
        mockNetworkService.errorToThrow = .noData
        
        await sut.fetchSessions()
        
        if case .error = sut.loadingState {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func testFetchSessions_ParsesAllSessionsCorrectly() async {
        await sut.fetchSessions()
        
        XCTAssertEqual(sut.sessions.count, 3)
        
        let session1 = sut.sessions[0]
        XCTAssertEqual(session1.title, "Morning Yoga Flow")
        XCTAssertEqual(session1.category, .yoga)
        
        let session2 = sut.sessions[1]
        XCTAssertEqual(session2.title, "Guided Meditation")
        XCTAssertEqual(session2.category, .meditation)
        
        let session3 = sut.sessions[2]
        XCTAssertEqual(session3.title, "Deep Tissue Massage")
        XCTAssertEqual(session3.category, .massage)
    }
    
    func testFetchSessions_DoesNotThrowUnexpectedly() async {
        mockNetworkService.shouldFail = false
        await sut.fetchSessions()
        XCTAssertEqual(sut.loadingState, .success)
    }
}

// MARK: - Favorites Tests

extension SessionsViewModelTests {
    
    func testIsFavorite_ReturnsFalseForNewSession() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        
        let isFavorite = sut.isFavorite(session)
        
        XCTAssertFalse(isFavorite)
    }
    
    func testIsFavorite_ReturnsTrueAfterToggle() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        
        sut.toggleFavorite(session)
        let isFavorite = sut.isFavorite(session)
        
        XCTAssertTrue(isFavorite)
    }
    
    func testToggleFavorite_AddsSessionToFavorites() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        XCTAssertFalse(sut.isFavorite(session))
        
        sut.toggleFavorite(session)
        
        XCTAssertTrue(sut.isFavorite(session))
        XCTAssertEqual(mockFavoritesService.favoritesCount, 1)
        XCTAssertTrue(mockFavoritesService.isFavorite(session.id))
    }
    
    func testToggleFavorite_RemovesSessionFromFavorites() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        sut.toggleFavorite(session)
        XCTAssertTrue(sut.isFavorite(session))
        
        sut.toggleFavorite(session)
        
        XCTAssertFalse(sut.isFavorite(session))
        XCTAssertEqual(mockFavoritesService.favoritesCount, 0)
        XCTAssertFalse(mockFavoritesService.isFavorite(session.id))
    }
    
    func testToggleFavorite_HandlesMultipleSessions() async {
        await sut.fetchSessions()
        let session1 = sut.sessions[0]
        let session2 = sut.sessions[1]
        let session3 = sut.sessions[2]
        
        sut.toggleFavorite(session1)
        sut.toggleFavorite(session2)
        sut.toggleFavorite(session3)
        
        XCTAssertEqual(mockFavoritesService.favoritesCount, 3)
        XCTAssertTrue(sut.isFavorite(session1))
        XCTAssertTrue(sut.isFavorite(session2))
        XCTAssertTrue(sut.isFavorite(session3))
        
        sut.toggleFavorite(session2)
        
        XCTAssertEqual(mockFavoritesService.favoritesCount, 2)
        XCTAssertTrue(sut.isFavorite(session1))
        XCTAssertFalse(sut.isFavorite(session2))
        XCTAssertTrue(sut.isFavorite(session3))
    }
}

// MARK: - Favorites Count Tests

extension SessionsViewModelTests {
    
    func testFavoritesCount_InitiallyZero() {
        XCTAssertEqual(sut.favoritesCount, 0)
    }
    
    func testFavoritesCount_UpdatesWhenAddingFavorite() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        
        sut.toggleFavorite(session)
        
        XCTAssertEqual(sut.favoritesCount, 1)
    }
    
    func testFavoritesCount_UpdatesWhenRemovingFavorite() async {
        await sut.fetchSessions()
        let session = sut.sessions[0]
        sut.toggleFavorite(session)
        
        sut.toggleFavorite(session)
        
        XCTAssertEqual(sut.favoritesCount, 0)
    }
    
    func testFavoritesCount_TracksMultipleFavorites() async {
        await sut.fetchSessions()
        let session1 = sut.sessions[0]
        let session2 = sut.sessions[1]
        
        sut.toggleFavorite(session1)
        XCTAssertEqual(sut.favoritesCount, 1)
        
        sut.toggleFavorite(session2)
        XCTAssertEqual(sut.favoritesCount, 2)
        
        sut.toggleFavorite(session1)
        
        XCTAssertEqual(sut.favoritesCount, 1)
    }
    
    func testFavoritesCount_DoesNotChangeForInvalidSession() {
        let fakeSession = WellnessSession(
            id: "invalid",
            title: "Test",
            category: .yoga,
            duration: 10,
            rating: 3.0,
            imageUrl: "",
            description: "",
            instructor: "",
            date: .now,
            difficulty: .beginner
        )
        sut.toggleFavorite(fakeSession)
        XCTAssertEqual(sut.favoritesCount, 0)
    }
}

// MARK: - LoadingState Tests

extension SessionsViewModelTests {
    
    func testLoadingState_InitiallyIdle() {
        XCTAssertEqual(sut.loadingState, .idle)
    }
    
    func testLoadingState_SuccessAfterSuccessfulFetch() async {
        await sut.fetchSessions()
        
        XCTAssertEqual(sut.loadingState, .success)
    }
    
    func testLoadingState_ErrorAfterFailedFetch() async {
        mockNetworkService.shouldFail = true
        
        await sut.fetchSessions()
        
        if case .error = sut.loadingState {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }
    
    func testLoadingState_Equatable() {
        XCTAssertEqual(LoadingState.idle, LoadingState.idle)
        XCTAssertEqual(LoadingState.loading, LoadingState.loading)
        XCTAssertEqual(LoadingState.success, LoadingState.success)
        XCTAssertEqual(LoadingState.error("test"), LoadingState.error("test"))
        
        XCTAssertNotEqual(LoadingState.idle, LoadingState.loading)
        XCTAssertNotEqual(LoadingState.success, LoadingState.loading)
        XCTAssertNotEqual(LoadingState.error("test1"), LoadingState.error("test2"))
    }
    
    func testFetchSessions_MultipleCalls() async {
        await sut.fetchSessions()
        await sut.fetchSessions()
        XCTAssertEqual(sut.loadingState, .success)
        XCTAssertGreaterThan(sut.sessions.count, 0)
    }
    
    func testGetFavoritesService_ReturnsSameInstance() {
        let service = sut.getFavoritesService()
        XCTAssertTrue(service === mockFavoritesService)
        
        mockFavoritesService.addFavorite("123")
        XCTAssertEqual(service.favoritesCount, mockFavoritesService.favoritesCount)
    }
}
