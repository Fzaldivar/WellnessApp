//
//  SessionRowView.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import SwiftUI

struct SessionRowView: View {
    
    let session: WellnessSession
    let isFavorite: Bool
    let onFavoriteToggle: () -> Void
    
    @State private var isFavoriteAnimating = false
    
    var body: some View {
        HStack(spacing: 12) {
            sessionImage
            
            VStack(alignment: .leading, spacing: 6) {
                Text(session.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                
                HStack(spacing: 8) {
                    categoryBadge
                    durationLabel
                }
                
                HStack(spacing: 12) {
                    ratingLabel
                    difficultyLabel
                }
            }
            
            Spacer()
            
            favoriteButton
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabelText)
        .accessibilityHint("Double tap to view session details")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Accessibility

private extension SessionRowView {
    var accessibilityLabelText: String {
        let favoriteStatus = isFavorite ? "Favorited" : "Not favorited"
        return """
        \(session.title). \
        \(session.category.displayName) session. \
        \(session.formattedDuration). \
        Rating \(session.formattedRating) out of 5. \
        \(session.difficulty.displayName) difficulty. \
        \(favoriteStatus)
        """
    }
}

// MARK: - Subviews

private extension SessionRowView {
    var sessionImage: some View {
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
                            .foregroundStyle(.white.opacity(0.6))
                    }
                
            @unknown default:
                imagePlaceholder
            }
        }
        .frame(width: 100, height: 100)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityLabel("Session image for \(session.title)")
        .accessibilityAddTraits(.isImage)
    }
    
    var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 10)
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
    }
    
    var categoryBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: session.category.icon)
                .font(.caption2)
            
            Text(session.category.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(session.category.color.opacity(0.15))
        )
        .foregroundStyle(session.category.color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(session.category.displayName) category")
    }
    
    var durationLabel: some View {
        HStack(spacing: 4) {
            Image(systemName: "clock")
                .font(.caption2)
            
            Text(session.formattedDuration)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Duration \(session.formattedDuration)")
    }
    
    var ratingLabel: some View {
        HStack(spacing: 4) {
            Image(systemName: "star.fill")
                .font(.caption2)
            
            Text(session.formattedRating)
                .font(.caption)
                .fontWeight(.semibold)
        }
        .foregroundStyle(.orange)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rating \(session.formattedRating) out of 5")
    }
    
    var difficultyLabel: some View {
        HStack(spacing: 4) {
            Image(systemName: session.difficulty.icon)
                .font(.caption2)
            
            Text(session.difficulty.displayName)
                .font(.caption)
                .fontWeight(.medium)
        }
        .foregroundStyle(.secondary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(session.difficulty.displayName) difficulty level")
    }
    
    var favoriteButton: some View {
        Button(action: {
            isFavoriteAnimating = true
            onFavoriteToggle()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isFavoriteAnimating = false
            }
        }) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .foregroundStyle(isFavorite ? .red : .gray)
                .scaleEffect(isFavorite ? 1.2 : 1.0)
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isFavorite)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
        .accessibilityHint("Double tap to toggle favorite status")
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Preview

#Preview {
    SessionRowView(
        session: WellnessSession(
            id: "1",
            title: "Morning Yoga Flow",
            category: .yoga,
            duration: 45,
            rating: 4.8,
            imageUrl: "https://picsum.photos/seed/yoga1/400/300",
            description: "Start your day with energizing yoga.",
            instructor: "Sarah Johnson",
            date: Date(),
            difficulty: .intermediate
        ),
        isFavorite: false,
        onFavoriteToggle: {}
    )
    .padding()
}
