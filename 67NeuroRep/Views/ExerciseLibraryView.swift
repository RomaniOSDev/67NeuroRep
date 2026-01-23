//
//  ExerciseLibraryView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct ExerciseLibraryView: View {
    @StateObject private var viewModel = LibraryViewModel()
    @State private var selectedExercise: Exercise?
    @State private var showingCustomExercise = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Category filter
                        categoryFilterView
                        
                        // Exercise grid
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 16),
                            GridItem(.flexible(), spacing: 16)
                        ], spacing: 16) {
                            ForEach(viewModel.filteredExercises) { exercise in
                                ExerciseCard(exercise: exercise) {
                                    selectedExercise = exercise
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Exercise Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCustomExercise = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $selectedExercise) { exercise in
                TempoBuilderView(exercise: exercise, initialTempo: exercise.recommendedTempo)
            }
            .sheet(isPresented: $showingCustomExercise) {
                CustomExerciseView(libraryViewModel: viewModel)
            }
            .onChange(of: showingCustomExercise) { isShowing in
                // Reload exercises when sheet is dismissed
                if !isShowing {
                    viewModel.loadCustomExercises()
                }
            }
        }
    }
    
    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                CategoryButton(
                    title: "All",
                    isSelected: viewModel.selectedCategory == nil
                ) {
                    viewModel.selectedCategory = nil
                }
                
                ForEach(ExerciseCategory.allCases, id: \.self) { category in
                    CategoryButton(
                        title: category.rawValue,
                        isSelected: viewModel.selectedCategory == category
                    ) {
                        viewModel.selectedCategory = category
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct ExerciseCard: View {
    let exercise: Exercise
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 12) {
                Image(systemName: exercise.icon)
                    .font(.system(size: 40))
                    .foregroundColor(.nrPeakFocus)
                
                Text(exercise.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                
                Text("Tempo: \(exercise.recommendedTempo.tempoString)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("Configure Tempo")
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.nrPeakFocus)
                    .cornerRadius(8)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(isSelected ? Color.nrPeakFocus : Color.white)
                .cornerRadius(20)
        }
    }
}

#Preview {
    ExerciseLibraryView()
}
