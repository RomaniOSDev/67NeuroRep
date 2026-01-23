//
//  Exercise.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation

enum ExerciseCategory: String, CaseIterable, Codable {
    case isolation = "Isolation"
    case compound = "Compound"
    case recovery = "Recovery"
    
    var icon: String {
        switch self {
        case .isolation: return "figure.arms.open"
        case .compound: return "figure.strengthtraining.traditional"
        case .recovery: return "figure.flexibility"
        }
    }
}

struct Exercise: Identifiable, Codable {
    let id: UUID
    let name: String
    let category: ExerciseCategory
    let icon: String
    let recommendedTempo: Tempo
    let description: String
    
    init(id: UUID = UUID(), name: String, category: ExerciseCategory, icon: String, recommendedTempo: Tempo, description: String = "") {
        self.id = id
        self.name = name
        self.category = category
        self.icon = icon
        self.recommendedTempo = recommendedTempo
        self.description = description
    }
}

struct Tempo: Codable, Equatable {
    var eccentric: Double      // Опускание (Control Phase)
    var pauseBottom: Double    // Пауза внизу
    var concentric: Double     // Подъём (Peak Focus)
    var pauseTop: Double       // Пауза вверху
    
    init(eccentric: Double = 4.0, pauseBottom: Double = 1.0, concentric: Double = 2.0, pauseTop: Double = 0.0) {
        self.eccentric = eccentric
        self.pauseBottom = pauseBottom
        self.concentric = concentric
        self.pauseTop = pauseTop
    }
    
    var totalDuration: Double {
        eccentric + pauseBottom + concentric + pauseTop
    }
    
    var tempoString: String {
        "\(Int(eccentric))-\(Int(pauseBottom))-\(Int(concentric))-\(Int(pauseTop))"
    }
}

enum RepPhase: String, CaseIterable {
    case eccentric = "CONTROL..."
    case pauseBottom = "PAUSE..."
    case concentric = "SQUEEZE!"
    case pauseTop = "TOP..."
    
    var color: String {
        switch self {
        case .eccentric: return "#153254"
        case .pauseBottom: return "#808080"
        case .concentric: return "#4A91D6"
        case .pauseTop: return "#808080"
        }
    }
    
    var duration: Double {
        // This will be set dynamically based on Tempo
        return 0
    }
}

struct RepSession: Identifiable, Codable {
    let id: UUID
    let exerciseId: UUID
    let exerciseName: String
    let tempo: Tempo
    let targetReps: Int
    var completedReps: Int
    let startTime: Date
    var endTime: Date?
    
    init(id: UUID = UUID(), exerciseId: UUID, exerciseName: String, tempo: Tempo, targetReps: Int, completedReps: Int = 0, startTime: Date = Date(), endTime: Date? = nil) {
        self.id = id
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.tempo = tempo
        self.targetReps = targetReps
        self.completedReps = completedReps
        self.startTime = startTime
        self.endTime = endTime
    }
}

struct RepQuality: Identifiable, Codable {
    let id: UUID
    let sessionId: UUID
    let muscleFeeling: Int      // 1-5
    let controlLevel: Int       // 1-5
    let distractions: String
    let date: Date
    
    var neuroScore: Double {
        (Double(muscleFeeling) * 2.0 + Double(controlLevel) * 1.0) / 3.0
    }
    
    init(id: UUID = UUID(), sessionId: UUID, muscleFeeling: Int, controlLevel: Int, distractions: String = "", date: Date = Date()) {
        self.id = id
        self.sessionId = sessionId
        self.muscleFeeling = muscleFeeling
        self.controlLevel = controlLevel
        self.distractions = distractions
        self.date = date
    }
}
