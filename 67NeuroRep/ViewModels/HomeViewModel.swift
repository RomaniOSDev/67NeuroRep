//
//  HomeViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    @Published var totalWorkouts: Int = 0
    @Published var averageScore: Double = 0.0
    @Published var currentStreak: Int = 0
    @Published var activeProgram: WorkoutProgram?
    @Published var quickStartExercises: [Exercise] = []
    @Published var recentWorkouts: [RepSession] = []
    @Published var motivationMessage: String = ""
    @Published var motivationIcon: String = "brain.head.profile"
    @Published var latestAchievement: Achievement?
    
    private let libraryViewModel = LibraryViewModel()
    
    func loadData() {
        loadStatistics()
        loadActiveProgram()
        loadQuickStartExercises()
        loadRecentWorkouts()
        loadMotivation()
        loadLatestAchievement()
    }
    
    private func loadStatistics() {
        let sessions = DataManager.shared.loadSessions()
        let qualities = DataManager.shared.loadQualities()
        
        totalWorkouts = sessions.count
        
        let scores = qualities.map { $0.neuroScore }
        averageScore = scores.isEmpty ? 0.0 : scores.reduce(0, +) / Double(scores.count)
        
        // Calculate streak
        currentStreak = calculateStreak(from: sessions)
    }
    
    private func calculateStreak(from sessions: [RepSession]) -> Int {
        guard !sessions.isEmpty else { return 0 }
        
        let calendar = Calendar.current
        let sortedSessions = sessions.sorted { $0.startTime > $1.startTime }
        
        var streak = 0
        var lastDate: Date?
        
        for session in sortedSessions {
            let sessionDate = calendar.startOfDay(for: session.startTime)
            let today = calendar.startOfDay(for: Date())
            
            if lastDate == nil {
                // First session
                if calendar.isDate(sessionDate, inSameDayAs: today) || 
                   calendar.isDate(sessionDate, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: today) ?? today) {
                    streak = 1
                    lastDate = sessionDate
                } else {
                    break
                }
            } else {
                let daysDifference = calendar.dateComponents([.day], from: sessionDate, to: lastDate!).day ?? 0
                if daysDifference == 1 {
                    streak += 1
                    lastDate = sessionDate
                } else {
                    break
                }
            }
        }
        
        return streak
    }
    
    private func loadActiveProgram() {
        let programs = DataManager.shared.loadPrograms()
        activeProgram = programs.first { $0.isActive && !$0.isCompleted }
    }
    
    private func loadQuickStartExercises() {
        quickStartExercises = libraryViewModel.exercises
    }
    
    private func loadRecentWorkouts() {
        let sessions = DataManager.shared.loadSessions()
        recentWorkouts = Array(sessions.sorted { $0.startTime > $1.startTime }.prefix(5))
    }
    
    private func loadMotivation() {
        let sessions = DataManager.shared.loadSessions()
        let qualities = DataManager.shared.loadQualities()
        
        if sessions.isEmpty {
            motivationMessage = "Start your first workout and feel the mind-muscle connection"
            motivationIcon = "figure.strengthtraining.traditional"
        } else if let lastQuality = qualities.last {
            if lastQuality.neuroScore >= 4.5 {
                motivationMessage = "Excellent focus! Keep building that connection"
                motivationIcon = "star.fill"
            } else if lastQuality.neuroScore >= 3.5 {
                motivationMessage = "Good work! Focus on quality over quantity"
                motivationIcon = "brain.head.profile"
            } else {
                motivationMessage = "Every rep is progress. Stay focused and present"
                motivationIcon = "figure.mind.and.body"
            }
        } else {
            motivationMessage = "Quality over quantity. Train the connection"
            motivationIcon = "brain.head.profile"
        }
    }
    
    private func loadLatestAchievement() {
        let achievements = DataManager.shared.loadAchievements()
        latestAchievement = achievements.sorted { $0.unlockedDate > $1.unlockedDate }.first
    }
}
