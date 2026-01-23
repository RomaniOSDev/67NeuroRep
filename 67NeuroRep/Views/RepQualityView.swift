//
//  RepQualityView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct RepQualityView: View {
    let session: RepSession
    @StateObject private var viewModel: RepQualityViewModel
    @Environment(\.dismiss) private var dismiss
    let onComplete: (() -> Void)?
    
    init(session: RepSession, onComplete: (() -> Void)? = nil) {
        self.session = session
        self.onComplete = onComplete
        _viewModel = StateObject(wrappedValue: RepQualityViewModel(session: session))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Session summary
                        sessionSummaryView
                            .padding(.top)
                        
                        // Quality questions
                        VStack(spacing: 24) {
                            // Muscle feeling
                            qualityQuestionView(
                                title: "How strongly did you feel the target muscle working?",
                                value: $viewModel.muscleFeeling,
                                color: .nrPeakFocus
                            )
                            
                            // Control level
                            qualityQuestionView(
                                title: "How controlled was the movement?",
                                value: $viewModel.controlLevel,
                                color: .nrControlPhase
                            )
                            
                            // Distractions
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Were there any distractions?")
                                    .font(.headline)
                                
                                TextField("Optional notes...", text: $viewModel.distractions, axis: .vertical)
                                    .textFieldStyle(.roundedBorder)
                                    .lineLimit(3...6)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // Neuro Score visualization
                        neuroScoreView
                            .padding(.horizontal)
                        
                        // History chart
                        if !viewModel.qualityHistory.isEmpty {
                            historyChartView
                                .padding(.horizontal)
                        }
                        
                        // Save button
                        Button(action: {
                            viewModel.saveQuality()
                            // Close the entire modal stack (RepQualityView and ActiveRepView)
                            if let onComplete = onComplete {
                                onComplete()
                            } else {
                                dismiss()
                            }
                        }) {
                            Text("Save & Finish")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.nrPeakFocus)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                }
            }
            .navigationTitle("Session Review")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private var sessionSummaryView: some View {
        VStack(spacing: 12) {
            Text(session.exerciseName)
                .font(.title2)
                .fontWeight(.semibold)
            
            HStack(spacing: 30) {
                VStack {
                    Text("\(session.completedReps)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.nrPeakFocus)
                    Text("Reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                VStack {
                    Text(session.tempo.tempoString)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.nrControlPhase)
                    Text("Tempo")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    private func qualityQuestionView(title: String, value: Binding<Int>, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
            
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { rating in
                    Button(action: {
                        value.wrappedValue = rating
                    }) {
                        Circle()
                            .fill(value.wrappedValue >= rating ? color : Color.gray.opacity(0.2))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Text("\(rating)")
                                    .font(.headline)
                                    .foregroundColor(value.wrappedValue >= rating ? .white : .gray)
                            )
                    }
                }
            }
            
            // Value indicator
            HStack {
                Text("1")
                    .font(.caption)
                    .foregroundColor(.secondary)
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 6)
                            .cornerRadius(3)
                        
                        Rectangle()
                            .fill(color)
                            .frame(width: geometry.size.width * (CGFloat(value.wrappedValue) / 5.0), height: 6)
                            .cornerRadius(3)
                    }
                }
                .frame(height: 6)
                Text("5")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    private var neuroScoreView: some View {
        VStack(spacing: 20) {
            Text("Neuro Score")
                .font(.title2)
                .fontWeight(.semibold)
            
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                    .frame(width: 200, height: 200)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: viewModel.neuroScore / 5.0)
                    .stroke(
                        Color.nrPeakFocus,
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: viewModel.neuroScore)
                
                // Score text
                VStack {
                    Text(String(format: "%.1f", viewModel.neuroScore))
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.nrPeakFocus)
                    Text("/ 5.0")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
            }
            
            Text("Quality: \(qualityDescription)")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
    }
    
    private var qualityDescription: String {
        let score = viewModel.neuroScore
        if score >= 4.5 { return "Exceptional" }
        if score >= 4.0 { return "Excellent" }
        if score >= 3.5 { return "Very Good" }
        if score >= 3.0 { return "Good" }
        if score >= 2.5 { return "Fair" }
        return "Needs Improvement"
    }
    
    private var historyChartView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("History")
                .font(.headline)
            
            if viewModel.qualityHistory.isEmpty {
                Text("No previous sessions")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                GeometryReader { geometry in
                    let maxScore: Double = 5.0
                    let barWidth = geometry.size.width / CGFloat(viewModel.qualityHistory.count)
                    
                    HStack(alignment: .bottom, spacing: 4) {
                        ForEach(viewModel.qualityHistory.suffix(10)) { quality in
                            Rectangle()
                                .fill(Color.nrPeakFocus)
                                .frame(
                                    width: max(barWidth - 4, 4),
                                    height: geometry.size.height * (CGFloat(quality.neuroScore) / CGFloat(maxScore))
                                )
                                .cornerRadius(2)
                        }
                    }
                }
                .frame(height: 150)
                
                Text("Average: \(String(format: "%.1f", viewModel.averageNeuroScore))")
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
    RepQualityView(
        session: RepSession(
            exerciseId: UUID(),
            exerciseName: "Bicep Curl",
            tempo: Tempo(),
            targetReps: 12,
            completedReps: 12
        )
    )
}
