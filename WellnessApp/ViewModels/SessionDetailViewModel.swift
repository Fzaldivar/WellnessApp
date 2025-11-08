//
//  SessionDetailViewModel.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

@MainActor
final class SessionDetailViewModel: ObservableObject {
    
    @Published private(set) var isFavorite: Bool
    
    private let session: WellnessSession
    private let favoritesService: FavoritesServiceProtocol
    
    init(
        session: WellnessSession,
        favoritesService: FavoritesServiceProtocol = FavoritesService()
    ) {
        self.session = session
        self.favoritesService = favoritesService
        self.isFavorite = favoritesService.isFavorite(session.id)
    }
    
    func toggleFavorite() {
        favoritesService.toggleFavorite(session.id)
        isFavorite = favoritesService.isFavorite(session.id)
    }
}
