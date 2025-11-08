//
//  SkeletonView.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 8/11/25.
//

import SwiftUI

struct SkeletonView: View {
    
    @State private var isAnimating = false
    
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color(.systemGray5),
                        Color(.systemGray6),
                        Color(.systemGray5)
                    ],
                    startPoint: isAnimating ? .leading : .trailing,
                    endPoint: isAnimating ? .trailing : .leading
                )
            )
            .onAppear {
                withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                    isAnimating = true
                }
            }
    }
}

struct SkeletonModifier: ViewModifier {
    let isLoading: Bool
    let width: CGFloat?
    let height: CGFloat?
    let cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        if isLoading {
            SkeletonView()
                .frame(width: width, height: height)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        } else {
            content
        }
    }
}

extension View {
    func skeleton(
        isLoading: Bool,
        width: CGFloat? = nil,
        height: CGFloat? = nil,
        cornerRadius: CGFloat = 8
    ) -> some View {
        modifier(SkeletonModifier(
            isLoading: isLoading,
            width: width,
            height: height,
            cornerRadius: cornerRadius
        ))
    }
}
