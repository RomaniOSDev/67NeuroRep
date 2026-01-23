//
//  ProgramsView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct ProgramsView: View {
    @StateObject private var viewModel = ProgramsViewModel()
    @State private var showingCreateProgram = false
    @State private var selectedProgram: WorkoutProgram?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                if viewModel.programs.isEmpty {
                    emptyStateView
                } else {
                    ScrollView {
                    VStack(spacing: 16) {
                        // Active programs
                        if !viewModel.programs.filter({ $0.isActive }).isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Active")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.programs.filter { $0.isActive }) { program in
                                    ProgramCard(program: program) {
                                        selectedProgram = program
                                    }
                                }
                            }
                        }
                        
                        // Completed programs
                        if !viewModel.programs.filter({ $0.isCompleted }).isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Completed")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.programs.filter { $0.isCompleted }) { program in
                                    ProgramCard(program: program) {
                                        selectedProgram = program
                                    }
                                }
                            }
                        }
                        
                        // Inactive programs
                        if !viewModel.programs.filter({ !$0.isActive && !$0.isCompleted }).isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Available")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                ForEach(viewModel.programs.filter { !$0.isActive && !$0.isCompleted }) { program in
                                    ProgramCard(program: program) {
                                        selectedProgram = program
                                    }
                                }
                            }
                        }
                    }
                        .padding()
                    }
                }
            }
            .navigationTitle("Workout Programs")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingCreateProgram = true
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateProgram) {
                CreateProgramView(viewModel: viewModel)
            }
            .sheet(item: $selectedProgram) { program in
                ProgramDetailView(program: program, viewModel: viewModel)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.nrPeakFocus)
            
            Text("No Programs Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Create your first workout program")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Button(action: {
                showingCreateProgram = true
            }) {
                Text("Create Program")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.nrPeakFocus)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

struct ProgramCard: View {
    let program: WorkoutProgram
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(program.name)
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    if program.isCompleted {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                            Text("COMPLETED")
                        }
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.green)
                        .cornerRadius(4)
                    } else if program.isActive {
                        Text("ACTIVE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.nrPeakFocus)
                            .cornerRadius(4)
                    }
                }
                
                if !program.description.isEmpty {
                    Text(program.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                HStack {
                    Label("\(program.exercises.count) exercises", systemImage: "figure.strengthtraining.traditional")
                    Spacer()
                    Label("\(program.duration) days", systemImage: "calendar")
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                if program.isActive {
                    ProgressView(value: program.progress)
                        .tint(Color.nrPeakFocus)
                    
                    Text("Day \(program.completedDays + 1) of \(program.duration)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else if program.isCompleted {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Completed \(program.completedDays)/\(program.duration) days")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ProgramsView()
}
