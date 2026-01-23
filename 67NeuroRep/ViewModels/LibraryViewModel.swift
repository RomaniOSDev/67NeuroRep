//
//  LibraryViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class LibraryViewModel: ObservableObject {
    @Published var exercises: [Exercise] = []
    @Published var selectedCategory: ExerciseCategory?
    
    init() {
        loadDefaultExercises()
        loadCustomExercises()
    }
    
    func loadCustomExercises() {
        let customExercises = DataManager.shared.loadCustomExercises()
        // Get IDs of current exercises
        let currentExerciseIds = Set(exercises.map { $0.id })
        // Add only new custom exercises that aren't already in the list
        let newCustomExercises = customExercises.filter { !currentExerciseIds.contains($0.id) }
        if !newCustomExercises.isEmpty {
            exercises.append(contentsOf: newCustomExercises)
        }
    }
    
    func refreshExercises() {
        // Reload all exercises from scratch
        loadDefaultExercises()
        loadCustomExercises()
    }
    
    func reloadExercises() {
        let defaultExercises = [
            // Isolation exercises
            Exercise(
                name: "Bicep Curl",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Focus on the bicep contraction at the peak"
            ),
            Exercise(
                name: "Tricep Extension",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the negative, explode on the positive"
            ),
            Exercise(
                name: "Lateral Raise",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 1.0),
                description: "Feel the deltoid working throughout"
            ),
            
            // Compound exercises
            Exercise(
                name: "Squat",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the descent, drive through the heels"
            ),
            Exercise(
                name: "Deadlift",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Feel the hamstrings and glutes engage"
            ),
            Exercise(
                name: "Bench Press",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the bar, explosive press"
            ),
            
            // Recovery exercises
            Exercise(
                name: "Hamstring Stretch",
                category: .recovery,
                icon: "figure.flexibility",
                recommendedTempo: Tempo(eccentric: 5.0, pauseBottom: 3.0, concentric: 2.0, pauseTop: 1.0),
                description: "Slow, controlled stretch with deep breathing"
            ),
            Exercise(
                name: "Shoulder Mobility",
                category: .recovery,
                icon: "figure.flexibility",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 2.0, concentric: 3.0, pauseTop: 1.0),
                description: "Focus on range of motion and breathing"
            )
        ]
        
        exercises = defaultExercises
        loadCustomExercises()
    }
    
    private func loadDefaultExercises() {
        exercises = [
            // Isolation exercises
            Exercise(
                name: "Bicep Curl",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Focus on the bicep contraction at the peak"
            ),
            Exercise(
                name: "Tricep Extension",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the negative, explode on the positive"
            ),
            Exercise(
                name: "Lateral Raise",
                category: .isolation,
                icon: "figure.arms.open",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 1.0),
                description: "Feel the deltoid working throughout"
            ),
            
            // Compound exercises
            Exercise(
                name: "Squat",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the descent, drive through the heels"
            ),
            Exercise(
                name: "Deadlift",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 3.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Feel the hamstrings and glutes engage"
            ),
            Exercise(
                name: "Bench Press",
                category: .compound,
                icon: "figure.strengthtraining.traditional",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 1.0, concentric: 2.0, pauseTop: 0.0),
                description: "Control the bar, explosive press"
            ),
            
            // Recovery exercises
            Exercise(
                name: "Hamstring Stretch",
                category: .recovery,
                icon: "figure.flexibility",
                recommendedTempo: Tempo(eccentric: 5.0, pauseBottom: 3.0, concentric: 2.0, pauseTop: 1.0),
                description: "Slow, controlled stretch with deep breathing"
            ),
            Exercise(
                name: "Shoulder Mobility",
                category: .recovery,
                icon: "figure.flexibility",
                recommendedTempo: Tempo(eccentric: 4.0, pauseBottom: 2.0, concentric: 3.0, pauseTop: 1.0),
                description: "Focus on range of motion and breathing"
            )
        ]
    }
    
    var filteredExercises: [Exercise] {
        if let category = selectedCategory {
            return exercises.filter { $0.category == category }
        }
        return exercises
    }
    
    var exercisesByCategory: [ExerciseCategory: [Exercise]] {
        Dictionary(grouping: exercises, by: { $0.category })
    }
}
