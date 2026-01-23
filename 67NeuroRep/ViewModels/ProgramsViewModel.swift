//
//  ProgramsViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class ProgramsViewModel: ObservableObject {
    @Published var programs: [WorkoutProgram] = []
    
    init() {
        loadPrograms()
    }
    
    func loadPrograms() {
        programs = DataManager.shared.loadPrograms()
    }
    
    func saveProgram(_ program: WorkoutProgram) {
        DataManager.shared.saveProgram(program)
        loadPrograms()
    }
    
    func updateProgram(_ program: WorkoutProgram) {
        DataManager.shared.updateProgram(program)
        loadPrograms()
    }
    
    func deleteProgram(_ program: WorkoutProgram) {
        DataManager.shared.deleteProgram(program)
        loadPrograms()
    }
    
    func activateProgram(_ program: WorkoutProgram) {
        var updatedProgram = program
        updatedProgram.isActive = true
        updatedProgram.startDate = Date()
        updatedProgram.completedDays = 0
        updatedProgram.completedExercises = []
        updatedProgram.isCompleted = false
        
        // Deactivate other programs
        for prog in programs where prog.isActive && prog.id != program.id {
            var deactivated = prog
            deactivated.isActive = false
            updateProgram(deactivated)
        }
        
        updateProgram(updatedProgram)
    }
    
    func completeExercise(_ exerciseId: UUID, in program: WorkoutProgram) {
        var updatedProgram = program
        if !updatedProgram.completedExercises.contains(exerciseId) {
            updatedProgram.completedExercises.append(exerciseId)
        }
        updatedProgram.lastWorkoutDate = Date()
        
        // Check if day is complete
        if updatedProgram.isDayComplete {
            completeDay(for: updatedProgram)
        } else {
            updateProgram(updatedProgram)
        }
    }
    
    func completeDay(for program: WorkoutProgram) {
        var updatedProgram = program
        updatedProgram.completedDays += 1
        updatedProgram.completedExercises = []
        
        // Check if program is complete
        if updatedProgram.completedDays >= updatedProgram.duration {
            updatedProgram.isCompleted = true
            updatedProgram.isActive = false
        }
        
        updateProgram(updatedProgram)
    }
    
    func completeProgram(_ program: WorkoutProgram) {
        var updatedProgram = program
        updatedProgram.isCompleted = true
        updatedProgram.isActive = false
        updateProgram(updatedProgram)
    }
    
    func resetProgram(_ program: WorkoutProgram) {
        var updatedProgram = program
        updatedProgram.completedDays = 0
        updatedProgram.completedExercises = []
        updatedProgram.isCompleted = false
        updatedProgram.lastWorkoutDate = nil
        updateProgram(updatedProgram)
    }
}
