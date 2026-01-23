//
//  TempoBuilderView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct TempoBuilderView: View {
    let exercise: Exercise
    let initialTempo: Tempo
    
    @StateObject private var viewModel: TempoBuilderViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var targetReps: Int = 12
    @State private var showingActiveSession = false
    
    init(exercise: Exercise, initialTempo: Tempo) {
        self.exercise = exercise
        self.initialTempo = initialTempo
        _viewModel = StateObject(wrappedValue: TempoBuilderViewModel(initialTempo: initialTempo))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Exercise info
                        VStack(spacing: 8) {
                            Image(systemName: exercise.icon)
                                .font(.system(size: 50))
                                .foregroundColor(.nrPeakFocus)
                            Text(exercise.name)
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                        .padding(.top, 20)
                        
                        // Tempo sliders
                        VStack(spacing: 24) {
                            TempoSlider(
                                title: "Eccentric (Control)",
                                subtitle: "Lowering phase",
                                value: $viewModel.tempo.eccentric,
                                color: .nrControlPhase,
                                range: 0...10
                            )
                            
                            TempoSlider(
                                title: "Pause Bottom",
                                subtitle: "Hold at bottom",
                                value: $viewModel.tempo.pauseBottom,
                                color: .nrPause,
                                range: 0...5
                            )
                            
                            TempoSlider(
                                title: "Concentric (Peak Focus)",
                                subtitle: "Lifting phase",
                                value: $viewModel.tempo.concentric,
                                color: .nrPeakFocus,
                                range: 0...10
                            )
                            
                            TempoSlider(
                                title: "Pause Top",
                                subtitle: "Hold at top",
                                value: $viewModel.tempo.pauseTop,
                                color: .nrPause,
                                range: 0...5
                            )
                        }
                        .padding(.horizontal)
                        
                        // Preview visualization
                        tempoPreviewView
                            .padding(.horizontal)
                        
                        // Reps selector
                        VStack(spacing: 12) {
                            Text("Target Reps")
                                .font(.headline)
                            Stepper(value: $targetReps, in: 1...50) {
                                Text("\(targetReps) reps")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        // Start button
                        Button(action: {
                            let session = RepSession(
                                exerciseId: exercise.id,
                                exerciseName: exercise.name,
                                tempo: viewModel.tempo,
                                targetReps: targetReps
                            )
                            showingActiveSession = true
                        }) {
                            Text("Start Session")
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
            .navigationTitle("Configure Tempo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                // Ensure view is properly initialized
            }
            .fullScreenCover(isPresented: $showingActiveSession) {
                let session = RepSession(
                    exerciseId: exercise.id,
                    exerciseName: exercise.name,
                    tempo: viewModel.tempo,
                    targetReps: targetReps
                )
                ActiveRepView(session: session)
            }
        }
    }
    
    private var tempoPreviewView: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Preview")
                    .font(.headline)
                Spacer()
                Button(action: {
                    if viewModel.previewProgress > 0 {
                        viewModel.stopPreview()
                    } else {
                        viewModel.startPreview()
                    }
                }) {
                    Text(viewModel.previewProgress > 0 ? "Stop" : "Play")
                        .font(.subheadline)
                        .foregroundColor(.nrPeakFocus)
                }
            }
            
            // Wave visualization
            GeometryReader { geometry in
                ZStack {
                    // Background
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                    
                    // Wave
                    TempoPreviewWaveShape(
                        phase: viewModel.previewPhase,
                        progress: viewModel.previewProgress,
                        tempo: viewModel.tempo
                    )
                    .stroke(
                        viewModel.previewPhase == .eccentric ? Color.nrControlPhase :
                        viewModel.previewPhase == .concentric ? Color.nrPeakFocus :
                        Color.nrPause,
                        lineWidth: 3
                    )
                    .frame(height: 100)
                }
            }
            .frame(height: 120)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
    }
}

struct TempoSlider: View {
    let title: String
    let subtitle: String
    @Binding var value: Double
    let color: Color
    let range: ClosedRange<Double>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(Int(value))s")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(color)
            }
            
            Slider(value: $value, in: range, step: 0.5)
                .tint(color)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct TempoPreviewWaveShape: Shape {
    let phase: RepPhase
    let progress: Double
    let tempo: Tempo
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        let centerY = height / 2
        
        // Calculate phase positions
        let totalDuration = tempo.totalDuration
        let eccentricEnd = tempo.eccentric / totalDuration
        let pauseBottomEnd = (tempo.eccentric + tempo.pauseBottom) / totalDuration
        let concentricEnd = (tempo.eccentric + tempo.pauseBottom + tempo.concentric) / totalDuration
        
        // Current position in the full cycle
        let currentPosition: Double
        switch phase {
        case .eccentric:
            currentPosition = eccentricEnd * progress
        case .pauseBottom:
            currentPosition = eccentricEnd + (pauseBottomEnd - eccentricEnd) * progress
        case .concentric:
            currentPosition = pauseBottomEnd + (concentricEnd - pauseBottomEnd) * progress
        case .pauseTop:
            currentPosition = concentricEnd + (1.0 - concentricEnd) * progress
        }
        
        let x = width * currentPosition
        
        // Draw wave based on phase
        path.move(to: CGPoint(x: 0, y: centerY))
        
        if currentPosition <= eccentricEnd {
            // Eccentric: descending wave
            let phaseProgress = currentPosition / eccentricEnd
            let points = 50
            for i in 0...points {
                let t = Double(i) / Double(points) * phaseProgress
                let waveX = width * t
                let waveY = centerY + sin(t * .pi * 4) * height * 0.3 * (1.0 - t)
                if i == 0 {
                    path.move(to: CGPoint(x: waveX, y: waveY))
                } else {
                    path.addLine(to: CGPoint(x: waveX, y: waveY))
                }
            }
        } else if currentPosition <= pauseBottomEnd {
            // Pause bottom: flat line
            path.addLine(to: CGPoint(x: width * eccentricEnd, y: centerY + height * 0.3))
            path.addLine(to: CGPoint(x: x, y: centerY + height * 0.3))
        } else if currentPosition <= concentricEnd {
            // Concentric: ascending wave
            let phaseStart = pauseBottomEnd
            let phaseProgress = (currentPosition - phaseStart) / (concentricEnd - phaseStart)
            let startX = width * phaseStart
            let startY = centerY + height * 0.3
            path.addLine(to: CGPoint(x: startX, y: startY))
            
            let points = 50
            for i in 0...points {
                let t = Double(i) / Double(points) * phaseProgress
                let waveX = startX + (x - startX) * t
                let waveY = startY - sin(t * .pi * 4) * height * 0.3 * t - height * 0.3 * t
                path.addLine(to: CGPoint(x: waveX, y: waveY))
            }
        } else {
            // Pause top: flat line at top
            let topY = centerY - height * 0.3
            path.addLine(to: CGPoint(x: width * concentricEnd, y: topY))
            path.addLine(to: CGPoint(x: x, y: topY))
        }
        
        return path
    }
}

#Preview {
    TempoBuilderView(
        exercise: Exercise(
            name: "Bicep Curl",
            category: .isolation,
            icon: "figure.arms.open",
            recommendedTempo: Tempo()
        ),
        initialTempo: Tempo()
    )
}
