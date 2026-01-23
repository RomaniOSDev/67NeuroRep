//
//  AchievementsView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct AchievementsView: View {
    @StateObject private var viewModel = AchievementsViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Summary
                        summaryView
                        
                        // Achievements grid
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(AchievementType.allCases, id: \.self) { type in
                                AchievementCard(
                                    type: type,
                                    isUnlocked: viewModel.isUnlocked(type)
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Achievements")
        }
        .onAppear {
            viewModel.checkAchievements()
        }
    }
    
    private var summaryView: some View {
        HStack(spacing: 20) {
            VStack {
                Text("\(viewModel.unlockedCount)")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.nrPeakFocus)
                Text("Unlocked")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Divider()
                .frame(height: 40)
            
            VStack {
                Text("\(AchievementType.allCases.count)")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Total")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

struct AchievementCard: View {
    let type: AchievementType
    let isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.system(size: 40))
                .foregroundColor(isUnlocked ? .nrPeakFocus : .gray.opacity(0.3))
            
            Text(type.title)
                .font(.headline)
                .multilineTextAlignment(.center)
            
            Text(type.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(isUnlocked ? Color.nrPeakFocus.opacity(0.1) : Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isUnlocked ? Color.nrPeakFocus : Color.clear, lineWidth: 2)
        )
    }
}

#Preview {
    AchievementsView()
}
