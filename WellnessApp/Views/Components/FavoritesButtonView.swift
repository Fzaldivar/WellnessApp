//
//  FavoritesButtonView.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 7/11/25.
//

import SwiftUI

struct FavoritesButtonView: View {
    let count: Int
    let color: Color
    let backgroundColor: Color
    
    @State private var isPulsing = false
    @State private var rotationAngleY: Double = 0
    @State private var scaleUp = false
    @State private var lastCount = 0
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "heart.fill")
                .foregroundStyle(color)
                .scaleEffect(isPulsing ? 1.15 : 1.0)
                .scaleEffect(scaleUp ? 1.4 : 1.0)
                .rotation3DEffect(
                    .degrees(rotationAngleY),
                    axis: (x: 0, y: 1, z: 0)
                )
                .animation(.easeInOut(duration: 0.6), value: rotationAngleY)
                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: scaleUp)
                .animation(
                    isPulsing
                        ? .easeInOut(duration: 0.9).repeatForever(autoreverses: true)
                        : .default,
                    value: isPulsing
                )
            
            Text("\(count)")
                .font(.subheadline)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(backgroundColor)
        )
        .onAppear {
            lastCount = count
            if count > 0 {
                isPulsing = true
            }
        }
        .onChange(of: count) {
            withAnimation {
                isPulsing = count > 0
            }
            
            if count > lastCount {
                withAnimation(.easeInOut(duration: 0.6)) {
                    rotationAngleY += 360
                    scaleUp = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        scaleUp = false
                    }
                }
            }
            lastCount = count
        }
    }
}

#Preview {
    @Previewable @State var count = 0
    
    VStack(spacing: 20) {
        FavoritesButtonView(
            count: count,
            color: .red,
            backgroundColor: Color(.systemGray6)
        )
        
        HStack {
            Button("−") {
                if count > 0 { count -= 1 }
            }
            .buttonStyle(.bordered)
            
            Button("+") {
                count += 1
            }
            .buttonStyle(.borderedProminent)
        }
    }
    .padding()
}
