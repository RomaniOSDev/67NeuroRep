//
//  HomeView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedExercise: Exercise?
    @State private var showingTempoBuilder = false
    @State private var selectedProgram: WorkoutProgram?
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Welcome header
                        welcomeHeader
                        
                        // Quick stats
                        quickStatsView
                        
                        // Active program card
                        if let activeProgram = viewModel.activeProgram {
                            activeProgramCard(program: activeProgram)
                        }
                        
                        // Quick start
                        quickStartSection
                        
                        // Recent workouts
                        if !viewModel.recentWorkouts.isEmpty {
                            recentWorkoutsSection
                        }
                        
                        // Motivation card
                        motivationCard
                    }
                    .padding()
                }
            }
            .navigationTitle("Neuro Rep")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .onAppear {
                viewModel.loadData()
            }
            .sheet(item: $selectedExercise) { exercise in
                TempoBuilderView(exercise: exercise, initialTempo: exercise.recommendedTempo)
            }
            .sheet(item: $selectedProgram) { program in
                ProgramDetailView(program: program, viewModel: ProgramsViewModel())
            }
        }
    }
    
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Welcome Back")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Train the connection, not just the muscle")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            LinearGradient(
                colors: [Color.nrPeakFocus.opacity(0.1), Color.nrControlPhase.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
    
    private var quickStatsView: some View {
        HStack(spacing: 12) {
            StatMiniCard(
                title: "Workouts",
                value: "\(viewModel.totalWorkouts)",
                icon: "figure.strengthtraining.traditional",
                color: .nrPeakFocus
            )
            
            StatMiniCard(
                title: "Avg Score",
                value: String(format: "%.1f", viewModel.averageScore),
                icon: "star.fill",
                color: .nrControlPhase
            )
            
            StatMiniCard(
                title: "Streak",
                value: "\(viewModel.currentStreak)",
                icon: "flame.fill",
                color: .orange
            )
        }
    }
    
    private func activeProgramCard(program: WorkoutProgram) -> some View {
        Button(action: {
            selectedProgram = program
        }) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Active Program")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(program.name)
                            .font(.title3)
                            .fontWeight(.semibold)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .foregroundColor(.secondary)
                }
                
                // Progress
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Day \(program.completedDays + 1) of \(program.duration)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("\(Int(program.progress * 100))%")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.nrPeakFocus)
                    }
                    
                    ProgressView(value: program.progress)
                        .tint(Color.nrPeakFocus)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Start")
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.quickStartExercises.prefix(6)) { exercise in
                        QuickExerciseCard(exercise: exercise) {
                            selectedExercise = exercise
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    private var recentWorkoutsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Workouts")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                NavigationLink(destination: StatisticsView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundColor(.nrPeakFocus)
                }
            }
            
            VStack(spacing: 12) {
                ForEach(viewModel.recentWorkouts.prefix(3)) { session in
                    RecentWorkoutRow(session: session)
                }
            }
        }
    }
    
    private var motivationCard: some View {
        VStack(spacing: 16) {
            Image(systemName: viewModel.motivationIcon)
                .font(.system(size: 50))
                .foregroundColor(.nrPeakFocus)
            
            Text(viewModel.motivationMessage)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
            
            if let achievement = viewModel.latestAchievement {
                HStack {
                    Image(systemName: achievement.icon)
                        .foregroundColor(.yellow)
                    Text("Achievement: \(achievement.title)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            LinearGradient(
                colors: [Color.nrPeakFocus.opacity(0.1), Color.nrControlPhase.opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(16)
    }
}

struct StatMiniCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct QuickExerciseCard: View {
    let exercise: Exercise
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                Image(systemName: exercise.icon)
                    .font(.system(size: 30))
                    .foregroundColor(.nrPeakFocus)
                
                Text(exercise.name)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .foregroundColor(.primary)
            }
            .frame(width: 100, height: 100)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct RecentWorkoutRow: View {
    let session: RepSession
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.exerciseName)
                    .font(.headline)
                
                Text(session.startTime, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.completedReps)/\(session.targetReps)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.nrPeakFocus)
                
                Text("reps")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

#Preview {
    HomeView()
}
