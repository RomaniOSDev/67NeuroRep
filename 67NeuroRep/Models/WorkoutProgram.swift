//
//  WorkoutProgram.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation

struct WorkoutProgram: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var description: String
    var exercises: [ProgramExercise]
    var duration: Int // days
    var isActive: Bool
    var startDate: Date?
    var completedDays: Int
    var isCompleted: Bool
    var completedExercises: [UUID] // IDs of completed exercises in current day
    var lastWorkoutDate: Date?
    
    init(id: UUID = UUID(), name: String, description: String = "", exercises: [ProgramExercise] = [], duration: Int = 7, isActive: Bool = false, startDate: Date? = nil, completedDays: Int = 0, isCompleted: Bool = false, completedExercises: [UUID] = [], lastWorkoutDate: Date? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.exercises = exercises
        self.duration = duration
        self.isActive = isActive
        self.startDate = startDate
        self.completedDays = completedDays
        self.isCompleted = isCompleted
        self.completedExercises = completedExercises
        self.lastWorkoutDate = lastWorkoutDate
    }
    
    var progress: Double {
        guard duration > 0 else { return 0.0 }
        return Double(completedDays) / Double(duration)
    }
    
    var isDayComplete: Bool {
        completedExercises.count >= exercises.count
    }
}

struct ProgramExercise: Identifiable, Codable, Equatable {
    let id: UUID
    let exerciseId: UUID
    let exerciseName: String
    var sets: Int
    var reps: Int
    var tempo: Tempo
    var restTime: Int // seconds
    
    init(id: UUID = UUID(), exerciseId: UUID, exerciseName: String, sets: Int = 3, reps: Int = 12, tempo: Tempo = Tempo(), restTime: Int = 60) {
        self.id = id
        self.exerciseId = exerciseId
        self.exerciseName = exerciseName
        self.sets = sets
        self.reps = reps
        self.tempo = tempo
        self.restTime = restTime
    }
}
