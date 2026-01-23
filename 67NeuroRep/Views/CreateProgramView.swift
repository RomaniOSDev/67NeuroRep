//
//  CreateProgramView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct CreateProgramView: View {
    @ObservedObject var viewModel: ProgramsViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var libraryViewModel = LibraryViewModel()
    
    @State private var programName = ""
    @State private var programDescription = ""
    @State private var duration = 7
    @State private var selectedExercises: [Exercise] = []
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                Form {
                    Section("Program Details") {
                        TextField("Program Name", text: $programName)
                        TextField("Description", text: $programDescription, axis: .vertical)
                            .lineLimit(3...6)
                        Stepper("Duration: \(duration) days", value: $duration, in: 1...30)
                    }
                    
                    Section("Exercises") {
                        ForEach(libraryViewModel.exercises) { exercise in
                            HStack {
                                Image(systemName: exercise.icon)
                                Text(exercise.name)
                                Spacer()
                                if selectedExercises.contains(where: { $0.id == exercise.id }) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.nrPeakFocus)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                toggleExercise(exercise)
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveProgram()
                    }
                    .disabled(programName.isEmpty || selectedExercises.isEmpty)
                }
            }
        }
    }
    
    private func toggleExercise(_ exercise: Exercise) {
        if let index = selectedExercises.firstIndex(where: { $0.id == exercise.id }) {
            selectedExercises.remove(at: index)
        } else {
            selectedExercises.append(exercise)
        }
    }
    
    private func saveProgram() {
        let programExercises = selectedExercises.map { exercise in
            ProgramExercise(
                exerciseId: exercise.id,
                exerciseName: exercise.name,
                sets: 3,
                reps: 12,
                tempo: exercise.recommendedTempo
            )
        }
        
        let program = WorkoutProgram(
            name: programName,
            description: programDescription,
            exercises: programExercises,
            duration: duration
        )
        
        viewModel.saveProgram(program)
        dismiss()
    }
}

#Preview {
    CreateProgramView(viewModel: ProgramsViewModel())
}
