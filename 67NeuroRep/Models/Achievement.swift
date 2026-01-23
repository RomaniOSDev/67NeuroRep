//
//  Achievement.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation

struct Achievement: Identifiable, Codable {
    let id: UUID
    let title: String
    let description: String
    let icon: String
    let unlockedDate: Date
    
    init(id: UUID = UUID(), title: String, description: String, icon: String, unlockedDate: Date = Date()) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.unlockedDate = unlockedDate
    }
}

enum AchievementType: String, CaseIterable {
    case firstWorkout = "First Steps"
    case tenWorkouts = "Getting Started"
    case fiftyWorkouts = "Dedicated"
    case hundredWorkouts = "Centurion"
    case perfectScore = "Perfectionist"
    case weekStreak = "Week Warrior"
    case monthStreak = "Monthly Master"
    
    var title: String {
        return rawValue
    }
    
    var description: String {
        switch self {
        case .firstWorkout: return "Complete your first workout"
        case .tenWorkouts: return "Complete 10 workouts"
        case .fiftyWorkouts: return "Complete 50 workouts"
        case .hundredWorkouts: return "Complete 100 workouts"
        case .perfectScore: return "Achieve a perfect Neuro Score of 5.0"
        case .weekStreak: return "Train 7 days in a row"
        case .monthStreak: return "Train 30 days in a row"
        }
    }
    
    var icon: String {
        switch self {
        case .firstWorkout: return "star.fill"
        case .tenWorkouts: return "figure.strengthtraining.traditional"
        case .fiftyWorkouts: return "figure.strengthtraining.functional"
        case .hundredWorkouts: return "trophy.fill"
        case .perfectScore: return "crown.fill"
        case .weekStreak: return "flame.fill"
        case .monthStreak: return "flame.fill"
        }
    }
}
