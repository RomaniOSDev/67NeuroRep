//
//  AchievementsViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class AchievementsViewModel: ObservableObject {
    @Published var unlockedAchievements: [Achievement] = []
    
    init() {
        loadAchievements()
    }
    
    func loadAchievements() {
        unlockedAchievements = DataManager.shared.loadAchievements()
    }
    
    func isUnlocked(_ type: AchievementType) -> Bool {
        unlockedAchievements.contains { $0.title == type.title }
    }
    
    var unlockedCount: Int {
        unlockedAchievements.count
    }
    
    func checkAchievements() {
        let sessions = DataManager.shared.loadSessions()
        let qualities = DataManager.shared.loadQualities()
        
        // Check first workout
        if sessions.count >= 1 && !isUnlocked(.firstWorkout) {
            unlockAchievement(.firstWorkout)
        }
        
        // Check workout counts
        if sessions.count >= 10 && !isUnlocked(.tenWorkouts) {
            unlockAchievement(.tenWorkouts)
        }
        
        if sessions.count >= 50 && !isUnlocked(.fiftyWorkouts) {
            unlockAchievement(.fiftyWorkouts)
        }
        
        if sessions.count >= 100 && !isUnlocked(.hundredWorkouts) {
            unlockAchievement(.hundredWorkouts)
        }
        
        // Check perfect score
        if qualities.contains(where: { $0.neuroScore >= 5.0 }) && !isUnlocked(.perfectScore) {
            unlockAchievement(.perfectScore)
        }
        
        // Check streaks
        checkStreaks()
    }
    
    private func checkStreaks() {
        let sessions = DataManager.shared.loadSessions()
        guard !sessions.isEmpty else { return }
        
        let calendar = Calendar.current
        let sortedSessions = sessions.sorted { $0.startTime < $1.startTime }
        
        var currentStreak = 1
        var lastDate = calendar.startOfDay(for: sortedSessions.last!.startTime)
        
        for i in (0..<sortedSessions.count - 1).reversed() {
            let sessionDate = calendar.startOfDay(for: sortedSessions[i].startTime)
            let daysDifference = calendar.dateComponents([.day], from: sessionDate, to: lastDate).day ?? 0
            
            if daysDifference == 1 {
                currentStreak += 1
                lastDate = sessionDate
            } else {
                break
            }
        }
        
        if currentStreak >= 7 && !isUnlocked(.weekStreak) {
            unlockAchievement(.weekStreak)
        }
        
        if currentStreak >= 30 && !isUnlocked(.monthStreak) {
            unlockAchievement(.monthStreak)
        }
    }
    
    private func unlockAchievement(_ type: AchievementType) {
        let achievement = Achievement(
            title: type.title,
            description: type.description,
            icon: type.icon
        )
        DataManager.shared.unlockAchievement(achievement)
        loadAchievements()
    }
}
