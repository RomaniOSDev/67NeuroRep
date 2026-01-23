//
//  StatisticsViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

struct ScoreDataPoint {
    let date: Date
    let score: Double
}

struct WeeklyStat {
    let week: String
    let count: Int
}

struct ExerciseStat {
    let name: String
    let count: Int
}

class StatisticsViewModel: ObservableObject {
    @Published var totalWorkouts: Int = 0
    @Published var averageNeuroScore: Double = 0.0
    @Published var recentScores: [ScoreDataPoint] = []
    @Published var weeklyStats: [WeeklyStat] = []
    @Published var topExercises: [ExerciseStat] = []
    
    init() {
        loadStatistics()
    }
    
    func loadStatistics() {
        let sessions = DataManager.shared.loadSessions()
        let qualities = DataManager.shared.loadQualities()
        
        totalWorkouts = sessions.count
        
        // Calculate average Neuro Score
        let scores = qualities.map { $0.neuroScore }
        averageNeuroScore = scores.isEmpty ? 0.0 : scores.reduce(0, +) / Double(scores.count)
        
        // Recent scores (last 30 days)
        let calendar = Calendar.current
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        let recentQualities = qualities.filter { $0.date >= thirtyDaysAgo }
            .sorted { $0.date < $1.date }
        
        recentScores = recentQualities.map { ScoreDataPoint(date: $0.date, score: $0.neuroScore) }
        
        // Weekly stats
        let groupedByWeek = Dictionary(grouping: sessions) { session in
            calendar.component(.weekOfYear, from: session.startTime)
        }
        
        weeklyStats = groupedByWeek.map { week, sessions in
            WeeklyStat(week: "Week \(week)", count: sessions.count)
        }
        .sorted { $0.week < $1.week }
        
        // Top exercises
        let exerciseCounts = Dictionary(grouping: sessions) { $0.exerciseName }
        topExercises = exerciseCounts.map { name, sessions in
            ExerciseStat(name: name, count: sessions.count)
        }
        .sorted { $0.count > $1.count }
    }
}
