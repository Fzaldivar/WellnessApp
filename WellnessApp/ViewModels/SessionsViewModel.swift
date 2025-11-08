//
//  SessionsViewModel.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

// MARK: - LoadingState

enum LoadingState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

// MARK: - SessionsViewModel

@MainActor
final class SessionsViewModel: ObservableObject {
    
    @Published private(set) var sessions: [WellnessSession] = []
    @Published private(set) var loadingState: LoadingState = .idle
    
    private let networkService: NetworkServiceProtocol
    private let favoritesService: FavoritesServiceProtocol
    
    var favoritesCount: Int {
        favoritesService.favoritesCount
    }
    
    init(
        networkService: NetworkServiceProtocol = NetworkService(),
        favoritesService: FavoritesServiceProtocol = FavoritesService()
    ) {
        self.networkService = networkService
        self.favoritesService = favoritesService
    }
    
    func fetchSessions() async {
        loadingState = .loading
        
        do {
            let fetchedSessions = try await networkService.fetchSessions()
            self.sessions = fetchedSessions
            self.loadingState = .success
        } catch {
            self.loadingState = .error(error.localizedDescription)
        }
    }
    
    func isFavorite(_ session: WellnessSession) -> Bool {
        return favoritesService.isFavorite(session.id)
    }
    
    func toggleFavorite(_ session: WellnessSession) {
        guard sessions.contains(where: { $0.id == session.id }) else { return }
        favoritesService.toggleFavorite(session.id)
        objectWillChange.send()
    }
    
    func getFavoritesService() -> FavoritesServiceProtocol {
        return favoritesService
    }
}
