//
//  CustomExerciseView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI
import Combine

struct CustomExerciseView: View {
    @Environment(\.dismiss) private var dismiss
    var libraryViewModel: LibraryViewModel?
    
    @State private var exerciseName = ""
    @State private var selectedCategory: ExerciseCategory = .isolation
    @State private var selectedIcon = "figure.arms.open"
    @State private var tempo = Tempo()
    @State private var description = ""
    
    init(libraryViewModel: LibraryViewModel? = nil) {
        self.libraryViewModel = libraryViewModel
    }
    
    let icons = [
        "figure.arms.open",
        "figure.strengthtraining.traditional",
        "figure.flexibility",
        "figure.run",
        "figure.walk",
        "figure.core.training"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                Form {
                    Section("Exercise Details") {
                        TextField("Exercise Name", text: $exerciseName)
                        
                        Picker("Category", selection: $selectedCategory) {
                            ForEach(ExerciseCategory.allCases, id: \.self) { category in
                                Text(category.rawValue).tag(category)
                            }
                        }
                        
                        Picker("Icon", selection: $selectedIcon) {
                            ForEach(icons, id: \.self) { icon in
                                HStack {
                                    Image(systemName: icon)
                                    Text(icon)
                                }
                                .tag(icon)
                            }
                        }
                        
                        TextField("Description", text: $description, axis: .vertical)
                            .lineLimit(3...6)
                    }
                    
                    Section("Recommended Tempo") {
                        TempoSlider(
                            title: "Eccentric",
                            subtitle: "Lowering phase",
                            value: $tempo.eccentric,
                            color: .nrControlPhase,
                            range: 0...10
                        )
                        
                        TempoSlider(
                            title: "Pause Bottom",
                            subtitle: "Hold at bottom",
                            value: $tempo.pauseBottom,
                            color: .nrPause,
                            range: 0...5
                        )
                        
                        TempoSlider(
                            title: "Concentric",
                            subtitle: "Lifting phase",
                            value: $tempo.concentric,
                            color: .nrPeakFocus,
                            range: 0...10
                        )
                        
                        TempoSlider(
                            title: "Pause Top",
                            subtitle: "Hold at top",
                            value: $tempo.pauseTop,
                            color: .nrPause,
                            range: 0...5
                        )
                    }
                }
            }
            .navigationTitle("New Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveExercise()
                    }
                    .disabled(exerciseName.isEmpty)
                }
            }
        }
    }
    
    private func saveExercise() {
        let exercise = Exercise(
            name: exerciseName,
            category: selectedCategory,
            icon: selectedIcon,
            recommendedTempo: tempo,
            description: description
        )
        
        DataManager.shared.saveCustomExercise(exercise)
        
        // Reload exercises in the library view model if provided
        if let viewModel = libraryViewModel {
            viewModel.loadCustomExercises()
        }
        
        dismiss()
    }
}

#Preview {
    CustomExerciseView()
}
