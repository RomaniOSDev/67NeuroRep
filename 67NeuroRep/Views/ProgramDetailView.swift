//
//  ProgramDetailView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct ProgramDetailView: View {
    @State private var program: WorkoutProgram
    @ObservedObject var viewModel: ProgramsViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingStartSession = false
    @State private var showingRecovery = false
    @State private var selectedExercise: ProgramExercise?
    @State private var currentSet = 1
    @State private var completedSession: RepSession?
    
    init(program: WorkoutProgram, viewModel: ProgramsViewModel) {
        self._program = State(initialValue: program)
        self.viewModel = viewModel
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        programInfoCard
                        exercisesListSection
                        actionButtonsSection
                    }
                    .padding()
                }
            }
            .navigationTitle("Program Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Reload program to get latest state
                if let updated = viewModel.programs.first(where: { $0.id == program.id }) {
                    program = updated
                }
            }
            .onChange(of: viewModel.programs) { _ in
                // Update program when viewModel changes
                if let updated = viewModel.programs.first(where: { $0.id == program.id }) {
                    program = updated
                }
            }
            .fullScreenCover(isPresented: $showingStartSession) {
                if let exercise = selectedExercise {
                    let session = RepSession(
                        exerciseId: exercise.exerciseId,
                        exerciseName: exercise.exerciseName,
                        tempo: exercise.tempo,
                        targetReps: exercise.reps
                    )
                    ActiveRepView(session: session) { completedSession in
                        self.completedSession = completedSession
                        showingStartSession = false
                        
                        // Mark exercise as completed in program
                        if program.isActive {
                            viewModel.completeExercise(exercise.id, in: program)
                            updateProgramFromViewModel()
                        }
                        
                        // Show recovery if not last set
                        if currentSet < exercise.sets {
                            showingRecovery = true
                        } else {
                            // All sets completed for this exercise
                            currentSet = 1
                        }
                    }
                }
            }
            .fullScreenCover(isPresented: $showingRecovery) {
                if let exercise = selectedExercise {
                    RecoveryView(restTime: exercise.restTime) {
                        showingRecovery = false
                        currentSet += 1
                        // Start next set
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            showingStartSession = true
                        }
                    }
                }
            }
        }
    }
    
    private var programInfoCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(program.name)
                    .font(.title)
                    .fontWeight(.bold)
                
                Spacer()
                
                if program.isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                        .font(.title2)
                }
            }
            
            if !program.description.isEmpty {
                Text(program.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Label("\(program.exercises.count) exercises", systemImage: "figure.strengthtraining.traditional")
                Spacer()
                Label("\(program.duration) days", systemImage: "calendar")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            
            if program.isActive {
                progressSection
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Progress")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Spacer()
                Text("\(program.completedDays)/\(program.duration) days")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: program.progress)
                .tint(Color.nrPeakFocus)
            
            if !program.isDayComplete {
                let dayNumber = program.completedDays + 1
                let completedCount = program.completedExercises.count
                let totalCount = program.exercises.count
                Text("Day \(dayNumber): \(completedCount)/\(totalCount) exercises")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, 8)
    }
    
    private var exercisesListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Exercises")
                .font(.headline)
                .padding(.horizontal)
            
            ForEach(program.exercises) { programExercise in
                let isCompleted = program.isActive && program.completedExercises.contains(programExercise.id)
                ExerciseRow(
                    programExercise: programExercise,
                    isCompleted: isCompleted
                ) {
                    selectedExercise = programExercise
                    currentSet = 1
                    showingStartSession = true
                }
            }
        }
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            if !program.isActive && !program.isCompleted {
                startProgramButton
            } else if program.isActive {
                if program.isDayComplete {
                    completeDayButton
                }
                completeProgramButton
            } else if program.isCompleted {
                restartProgramButton
            }
        }
        .padding()
    }
    
    private var startProgramButton: some View {
        Button(action: {
            viewModel.activateProgram(program)
            dismiss()
        }) {
            Text("Start Program")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.nrPeakFocus)
                .cornerRadius(12)
        }
    }
    
    private var completeDayButton: some View {
        Button(action: {
            viewModel.completeDay(for: program)
            updateProgramFromViewModel()
        }) {
            Text("Complete Day")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .cornerRadius(12)
        }
    }
    
    private var completeProgramButton: some View {
        Button(action: {
            viewModel.completeProgram(program)
            updateProgramFromViewModel()
        }) {
            Text("Complete Program")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.nrControlPhase)
                .cornerRadius(12)
        }
    }
    
    private var restartProgramButton: some View {
        Button(action: {
            viewModel.resetProgram(program)
            updateProgramFromViewModel()
        }) {
            Text("Restart Program")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.nrPeakFocus)
                .cornerRadius(12)
        }
    }
    
    private func updateProgramFromViewModel() {
        if let updated = viewModel.programs.first(where: { $0.id == program.id }) {
            program = updated
        }
    }
}

struct ExerciseRow: View {
    let programExercise: ProgramExercise
    let isCompleted: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(programExercise.exerciseName)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        if isCompleted {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                                .font(.subheadline)
                        }
                    }
                    
                    Text("\(programExercise.sets) sets × \(programExercise.reps) reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("Tempo: \(programExercise.tempo.tempoString)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(isCompleted ? Color.green.opacity(0.1) : Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(isCompleted ? Color.green : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProgramDetailView(
        program: WorkoutProgram(
            name: "Test Program",
            exercises: []
        ),
        viewModel: ProgramsViewModel()
    )
}
