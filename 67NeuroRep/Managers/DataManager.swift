//
//  DataManager.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation

class DataManager {
    static let shared = DataManager()
    
    private let userDefaults = UserDefaults.standard
    private let sessionsKey = "savedSessions"
    private let qualitiesKey = "savedQualities"
    private let customExercisesKey = "customExercises"
    private let programsKey = "workoutPrograms"
    private let achievementsKey = "achievements"
    
    private init() {}
    
    // MARK: - Sessions
    func saveSession(_ session: RepSession) {
        var sessions = loadSessions()
        sessions.append(session)
        saveSessions(sessions)
    }
    
    func loadSessions() -> [RepSession] {
        guard let data = userDefaults.data(forKey: sessionsKey),
              let sessions = try? JSONDecoder().decode([RepSession].self, from: data) else {
            return []
        }
        return sessions
    }
    
    private func saveSessions(_ sessions: [RepSession]) {
        if let data = try? JSONEncoder().encode(sessions) {
            userDefaults.set(data, forKey: sessionsKey)
        }
    }
    
    // MARK: - Qualities
    func saveQuality(_ quality: RepQuality) {
        var qualities = loadQualities()
        qualities.append(quality)
        saveQualities(qualities)
    }
    
    func loadQualities() -> [RepQuality] {
        guard let data = userDefaults.data(forKey: qualitiesKey),
              let qualities = try? JSONDecoder().decode([RepQuality].self, from: data) else {
            return []
        }
        return qualities
    }
    
    private func saveQualities(_ qualities: [RepQuality]) {
        if let data = try? JSONEncoder().encode(qualities) {
            userDefaults.set(data, forKey: qualitiesKey)
        }
    }
    
    // MARK: - Custom Exercises
    func saveCustomExercise(_ exercise: Exercise) {
        var exercises = loadCustomExercises()
        exercises.append(exercise)
        saveCustomExercises(exercises)
    }
    
    func loadCustomExercises() -> [Exercise] {
        guard let data = userDefaults.data(forKey: customExercisesKey),
              let exercises = try? JSONDecoder().decode([Exercise].self, from: data) else {
            return []
        }
        return exercises
    }
    
    func deleteCustomExercise(_ exercise: Exercise) {
        var exercises = loadCustomExercises()
        exercises.removeAll { $0.id == exercise.id }
        saveCustomExercises(exercises)
    }
    
    private func saveCustomExercises(_ exercises: [Exercise]) {
        if let data = try? JSONEncoder().encode(exercises) {
            userDefaults.set(data, forKey: customExercisesKey)
        }
    }
    
    // MARK: - Workout Programs
    func saveProgram(_ program: WorkoutProgram) {
        var programs = loadPrograms()
        programs.append(program)
        savePrograms(programs)
    }
    
    func loadPrograms() -> [WorkoutProgram] {
        guard let data = userDefaults.data(forKey: programsKey),
              let programs = try? JSONDecoder().decode([WorkoutProgram].self, from: data) else {
            return []
        }
        return programs
    }
    
    func updateProgram(_ program: WorkoutProgram) {
        var programs = loadPrograms()
        if let index = programs.firstIndex(where: { $0.id == program.id }) {
            programs[index] = program
            savePrograms(programs)
        }
    }
    
    func deleteProgram(_ program: WorkoutProgram) {
        var programs = loadPrograms()
        programs.removeAll { $0.id == program.id }
        savePrograms(programs)
    }
    
    private func savePrograms(_ programs: [WorkoutProgram]) {
        if let data = try? JSONEncoder().encode(programs) {
            userDefaults.set(data, forKey: programsKey)
        }
    }
    
    // MARK: - Achievements
    func unlockAchievement(_ achievement: Achievement) {
        var achievements = loadAchievements()
        if !achievements.contains(where: { $0.id == achievement.id }) {
            achievements.append(achievement)
            saveAchievements(achievements)
        }
    }
    
    func loadAchievements() -> [Achievement] {
        guard let data = userDefaults.data(forKey: achievementsKey),
              let achievements = try? JSONDecoder().decode([Achievement].self, from: data) else {
            return []
        }
        return achievements
    }
    
    private func saveAchievements(_ achievements: [Achievement]) {
        if let data = try? JSONEncoder().encode(achievements) {
            userDefaults.set(data, forKey: achievementsKey)
        }
    }
}
