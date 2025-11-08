//
//  SessionsListView.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import SwiftUI

struct SessionsListView: View {
    
    @StateObject private var viewModel = SessionsViewModel()
    @State private var selectedSession: WellnessSession?
    
    var body: some View {
        NavigationStack {
            contentView
                .navigationTitle("Wellness Sessions")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        favoritesToolbarButton
                    }
                }
                .task {
                    if viewModel.sessions.isEmpty {
                        await viewModel.fetchSessions()
                    }
                }
        }
    }
}

// MARK: - Toolbar Components

private extension SessionsListView {
    var favoritesToolbarButton: some View {
        FavoritesButtonView(
            count: viewModel.favoritesCount,
            color: .red,
            backgroundColor: Color(.systemGray6)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(favoritesAccessibilityLabel)
        .accessibilityAddTraits(.isStaticText)
    }
    
    var favoritesAccessibilityLabel: String {
        let count = viewModel.favoritesCount
        if count == 0 {
            return "No favorite sessions"
        } else if count == 1 {
            return "1 favorite session"
        } else {
            return "\(count) favorite sessions"
        }
    }
}

// MARK: - Content View

private extension SessionsListView {
    @ViewBuilder
    var contentView: some View {
        switch viewModel.loadingState {
        case .idle,
                .loading where !viewModel.sessions.isEmpty:
            sessionsList
            
        case .success:
            if viewModel.sessions.isEmpty {
                EmptyStateView(
                    icon: "tray",
                    title: "No Sessions Found",
                    message: "Check back later for new wellness sessions"
                )
            } else {
                sessionsList
            }
            
        case .error(let message):
            ErrorView(message: message) {
                Task {
                    await viewModel.fetchSessions()
                }
            }
            
        case .loading:
            skeletonList
        }
    }
    
    var sessionsList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.sessions) { session in
                    SessionRowView(
                        session: session,
                        isFavorite: viewModel.isFavorite(session),
                        onFavoriteToggle: {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                viewModel.toggleFavorite(session)
                            }
                        }
                    )
                    .onTapGesture {
                        selectedSession = session
                    }
                }
            }
            .padding()
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Wellness sessions list")
        .accessibilityHint("\(viewModel.sessions.count) sessions available")
        .sheet(item: $selectedSession) { session in
            SessionDetailView(
                session: session,
                favoritesService: viewModel.getFavoritesService()
            )
        }
        .onChange(of: selectedSession) { oldValue, newValue in
            if newValue == nil {
                viewModel.objectWillChange.send()
            }
        }
    }
    
    var skeletonList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(0..<6, id: \.self) { _ in
                    SessionRowSkeleton()
                }
            }
            .padding()
        }
        .accessibilityLabel("Loading wellness sessions")
        .accessibilityAddTraits(.updatesFrequently)
    }
}

// MARK: - Preview

#Preview {
    SessionsListView()
}
