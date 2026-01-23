//
//  StatisticsView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Summary cards
                        summaryCards
                        
                        // Neuro Score chart
                        neuroScoreChart
                        
                        // Workout frequency
                        workoutFrequencyChart
                        
                        // Exercise breakdown
                        exerciseBreakdown
                    }
                    .padding()
                }
            }
            .navigationTitle("Statistics")
        }
    }
    
    private var summaryCards: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Total Workouts",
                value: "\(viewModel.totalWorkouts)",
                icon: "figure.strengthtraining.traditional",
                color: .nrPeakFocus
            )
            
            StatCard(
                title: "Avg Score",
                value: String(format: "%.1f", viewModel.averageNeuroScore),
                icon: "star.fill",
                color: .nrControlPhase
            )
        }
    }
    
    private var neuroScoreChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Neuro Score Trend")
                .font(.title2)
                .fontWeight(.semibold)
            
            SimpleLineChart(data: viewModel.recentScores.map { $0.score })
                .frame(height: 200)
                .padding()
                .background(Color.white)
                .cornerRadius(12)
        }
    }
    
    private var workoutFrequencyChart: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Workout Frequency")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                ForEach(viewModel.weeklyStats, id: \.week) { stat in
                    HStack {
                        Text(stat.week)
                            .font(.subheadline)
                            .frame(width: 80, alignment: .leading)
                        
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .frame(height: 20)
                                    .cornerRadius(10)
                                
                                Rectangle()
                                    .fill(Color.nrPeakFocus)
                                    .frame(width: geometry.size.width * CGFloat(stat.count) / CGFloat(max(viewModel.weeklyStats.map { $0.count }.max() ?? 1, 1)), height: 20)
                                    .cornerRadius(10)
                            }
                        }
                        .frame(height: 20)
                        
                        Text("\(stat.count)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .frame(width: 30)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }
    
    private var exerciseBreakdown: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Exercises")
                .font(.title2)
                .fontWeight(.semibold)
            
            ForEach(viewModel.topExercises.prefix(5), id: \.name) { exercise in
                HStack {
                    Text(exercise.name)
                        .font(.headline)
                    Spacer()
                    Text("\(exercise.count) workouts")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
            }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text(value)
                .font(.title)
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

struct SimpleLineChart: View {
    let data: [Double]
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard !data.isEmpty else { return }
                let maxValue = data.max() ?? 1.0
                let minValue = data.min() ?? 0.0
                let range = maxValue - minValue
                
                let stepX = geometry.size.width / CGFloat(max(data.count - 1, 1))
                let stepY = range > 0 ? geometry.size.height / CGFloat(range) : 0
                
                for (index, value) in data.enumerated() {
                    let x = CGFloat(index) * stepX
                    let y = geometry.size.height - (CGFloat(value - minValue) * stepY)
                    
                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(Color.nrPeakFocus, lineWidth: 2)
        }
    }
}

#Preview {
    StatisticsView()
}
