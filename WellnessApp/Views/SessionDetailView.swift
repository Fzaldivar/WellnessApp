//
//  SessionDetailView.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import SwiftUI

struct SessionDetailView: View {
    
    let session: WellnessSession
    @StateObject private var viewModel: SessionDetailViewModel
    
    @Environment(\.dismiss) private var dismiss
    @State private var isFavoriteAnimating = false
    
    init(session: WellnessSession, favoritesService: FavoritesServiceProtocol = FavoritesService()) {
        self.session = session
        _viewModel = StateObject(wrappedValue: SessionDetailViewModel(
            session: session,
            favoritesService: favoritesService
        ))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    heroImage
                    
                    VStack(alignment: .leading, spacing: 24) {
                        headerSection
                        Divider()
                        metadataSection
                        Divider()
                        descriptionSection
                        Divider()
                        instructorSection
                        Divider()
                        scheduleSection
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationTitle(session.title)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    closeButton
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    favoriteButton
                }
            }
        }
    }
}

// MARK: - Subviews

private extension SessionDetailView {
    var heroImage: some View {
        AsyncImage(url: URL(string: session.imageUrl)) { phase in
            switch phase {
            case .empty:
                imagePlaceholder
                    .overlay {
                        ProgressView()
                            .tint(.white)
                    }
                
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                
            case .failure:
                imagePlaceholder
                    .overlay {
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundStyle(.white.opacity(0.6))
                    }
                
            @unknown default:
                imagePlaceholder
            }
        }
        .frame(height: 300)
        .clipped()
        .overlay(alignment: .bottomLeading) {
            categoryBadge
                .padding()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Session image for \(session.title)")
        .accessibilityAddTraits(.isImage)
    }
    
    var imagePlaceholder: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        session.category.color.opacity(0.4),
                        session.category.color.opacity(0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
    }
    
    var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(session.title)
                .font(.title)
                .fontWeight(.bold)
            
            HStack(spacing: 16) {
                ratingLabel
                difficultyLabel
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(session.title). Rating \(session.formattedRating) out of 5. \(session.difficulty.displayName) difficulty")
    }
    
    var metadataSection: some View {
        HStack(spacing: 24) {
            metadataItem(
                icon: "clock",
                title: "Duration",
                value: session.formattedDuration
            )
            
            metadataItem(
                icon: "calendar",
                title: "Category",
                value: session.category.displayName
            )
        }
    }
    
    func metadataItem(icon: String, title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
    
    var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.headline)
            
            Text(session.description)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("About this session: \(session.description)")
    }
    
    var instructorSection: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [
                            session.category.color.opacity(0.3),
                            session.category.color.opacity(0.6)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 50, height: 50)
                .overlay {
                    Image(systemName: "person.fill")
                        .foregroundStyle(.white)
                }
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Instructor")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                Text(session.instructor)
                    .font(.headline)
            }
            
            Spacer()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Instructor: \(session.instructor)")
    }
    
    var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scheduled For")
                .font(.headline)
            
            HStack(spacing: 12) {
                Image(systemName: "calendar")
                    .font(.title2)
                    .foregroundStyle(session.category.color)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(session.formattedDate)
                        .font(.body)
                        .fontWeight(.medium)
                    
                    Text("Tap to add to calendar")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
            )
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Scheduled for \(session.formattedDate)")
        .accessibilityHint("Tap to add to calendar")
        .accessibilityAddTraits(.isButton)
    }
    
    var categoryBadge: some View {
        HStack(spacing: 6) {
            Image(systemName: session.category.icon)
            Text(session.category.displayName)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
        )
        .foregroundStyle(.white)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(session.category.displayName) category")
    }
    
    var ratingLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: "star.fill")
            Text(session.formattedRating)
                .fontWeight(.semibold)
        }
        .font(.subheadline)
        .foregroundStyle(.orange)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating \(session.formattedRating) out of 5")
    }
    
    var difficultyLabel: some View {
        HStack(spacing: 6) {
            Image(systemName: session.difficulty.icon)
            Text(session.difficulty.displayName)
                .fontWeight(.medium)
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(session.difficulty.displayName) difficulty level")
    }
    
    var closeButton: some View {
        Button(action: { dismiss() }) {
            Image(systemName: "xmark.circle.fill")
                .font(.title3)
                .foregroundStyle(.secondary)
                .symbolRenderingMode(.hierarchical)
        }
        .accessibilityLabel("Close")
        .accessibilityHint("Double tap to close session details")
    }
    
    var favoriteButton: some View {
        Button(action: {
            isFavoriteAnimating = true
            viewModel.toggleFavorite()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFavoriteAnimating = false
            }
        }) {
            FavoritesButtonView(
                count: viewModel.isFavorite ? 1 : 0,
                color: viewModel.isFavorite ? .red : .gray,
                backgroundColor: Color(.systemGray6)
            )
            .frame(width: 50, height: 30)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(viewModel.isFavorite ? "Remove from favorites" : "Add to favorites")
        .accessibilityHint("Double tap to toggle favorite status")
        .accessibilityValue(viewModel.isFavorite ? "Favorited" : "Not favorited")
    }
}

// MARK: - Preview

#Preview {
    SessionDetailView(
        session: WellnessSession(
            id: "1",
            title: "Morning Yoga Flow",
            category: .yoga,
            duration: 45,
            rating: 4.8,
            imageUrl: "https://picsum.photos/seed/yoga1/400/300",
            description: "Start your day with this energizing yoga flow. Perfect for building strength and flexibility.",
            instructor: "Sarah Johnson",
            date: Date(),
            difficulty: .intermediate
        ),
        favoritesService: FavoritesService()
    )
}
