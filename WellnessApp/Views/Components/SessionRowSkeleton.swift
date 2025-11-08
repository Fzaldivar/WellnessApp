//
//  SessionRowSkeleton.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 8/11/25.
//

import SwiftUI

struct SessionRowSkeleton: View {
    
    var body: some View {
        HStack(spacing: 12) {
            SkeletonView()
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 8) {
                SkeletonView()
                    .frame(width: 180, height: 20)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                
                SkeletonView()
                    .frame(width: 140, height: 16)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                
                HStack(spacing: 8) {
                    SkeletonView()
                        .frame(width: 60, height: 20)
                        .clipShape(Capsule())
                    
                    SkeletonView()
                        .frame(width: 60, height: 20)
                        .clipShape(Capsule())
                }
                
                HStack(spacing: 12) {
                    SkeletonView()
                        .frame(width: 50, height: 16)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                    
                    SkeletonView()
                        .frame(width: 70, height: 16)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
            }
            
            Spacer()
            
            SkeletonView()
                .frame(width: 30, height: 30)
                .clipShape(Circle())
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 2)
        )
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 16) {
        SessionRowSkeleton()
        SessionRowSkeleton()
        SessionRowSkeleton()
    }
    .padding()
}
