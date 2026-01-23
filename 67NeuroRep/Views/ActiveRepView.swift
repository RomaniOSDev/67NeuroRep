//
//  ActiveRepView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct ActiveRepView: View {
    let session: RepSession
    @StateObject private var viewModel: ActiveRepViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showingQualityView = false
    var onSessionComplete: ((RepSession) -> Void)?
    
    init(session: RepSession, onSessionComplete: ((RepSession) -> Void)? = nil) {
        self.session = session
        self.onSessionComplete = onSessionComplete
        _viewModel = StateObject(wrappedValue: ActiveRepViewModel(session: session))
    }
    
    var body: some View {
        ZStack {
            // Dynamic background
            phaseBackground
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.3), value: viewModel.currentPhase)
            
            VStack {
                // Rep counter
                HStack {
                    Spacer()
                    Text("Rep \(viewModel.currentRep)/\(viewModel.session.targetReps)")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.8))
                        .padding()
                }
                .padding()
                
                Spacer()
                
                // Central phase indicator
                phaseIndicator
                    .frame(width: 200, height: 200)
                
                Spacer()
                
                // Phase text
                phaseText
                    .padding(.bottom, 40)
                
                // Control buttons
                controlButtons
                    .padding(.bottom, 40)
            }
            
            // Animated wave
            animatedWave
                .ignoresSafeArea()
        }
        .onAppear {
            viewModel.start()
        }
        .onDisappear {
            viewModel.stop()
        }
        .fullScreenCover(isPresented: $showingQualityView) {
            RepQualityView(session: viewModel.session) {
                // Close RepQualityView first, then close ActiveRepView
                showingQualityView = false
                // Small delay to ensure RepQualityView closes first
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    dismiss()
                }
            }
        }
        .onChange(of: viewModel.session.completedReps) { newValue in
            if newValue >= viewModel.session.targetReps {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    if onSessionComplete != nil {
                        // If callback provided, use it (for programs)
                        onSessionComplete?(viewModel.session)
                        dismiss()
                    } else {
                        // Otherwise show quality view
                        showingQualityView = true
                    }
                }
            }
        }
    }
    
    private var phaseBackground: some View {
        PhaseBackgroundView(
            phase: viewModel.currentPhase,
            progress: viewModel.phaseProgress
        )
    }
    
    private var phaseIndicator: some View {
        PhaseIndicatorView(
            phase: viewModel.currentPhase,
            progress: viewModel.phaseProgress
        )
    }
    
    private var phaseText: some View {
        Text(viewModel.currentPhase.rawValue)
            .font(.system(size: 48, weight: viewModel.currentPhase == .concentric ? .bold : .semibold))
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
            .animation(.easeInOut(duration: 0.3), value: viewModel.currentPhase)
    }
    
    private var controlButtons: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                Button(action: {
                    if viewModel.isPaused {
                        viewModel.resume()
                    } else {
                        viewModel.pause()
                    }
                }) {
                    Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                        .font(.title2)
                        .foregroundColor(.white)
                        .frame(width: 60, height: 60)
                        .background(Color.nrControlPhase)
                        .clipShape(Circle())
                }
                
                if viewModel.canStartNextRep {
                    Button(action: {
                        viewModel.nextRep()
                    }) {
                        Text("Next Rep")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.nrPeakFocus)
                            .cornerRadius(25)
                    }
                }
            }
            
            // Finish button
            Button(action: {
                viewModel.finishExercise()
            }) {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Finish Exercise")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .cornerRadius(12)
            }
        }
    }
    
    private var animatedWave: some View {
        GeometryReader { geometry in
            ZStack {
                // Multiple wave layers for depth
                ForEach(0..<3) { index in
                    WaveAnimationView(
                        phase: viewModel.currentPhase,
                        progress: viewModel.phaseProgress,
                        tempo: viewModel.session.tempo,
                        color: (viewModel.currentPhase == .eccentric ? Color.nrControlPhase :
                               viewModel.currentPhase == .concentric ? Color.nrPeakFocus :
                               Color.nrPause).opacity(0.3 - Double(index) * 0.1),
                        layerOffset: Double(index) * 0.3
                    )
                    .frame(height: geometry.size.height)
                }
            }
        }
    }
}

struct WaveAnimationView: View {
    let phase: RepPhase
    let progress: Double
    let tempo: Tempo
    let color: Color
    let layerOffset: Double
    
    init(phase: RepPhase, progress: Double, tempo: Tempo, color: Color, layerOffset: Double = 0.0) {
        self.phase = phase
        self.progress = progress
        self.tempo = tempo
        self.color = color
        self.layerOffset = layerOffset
    }
    
    var body: some View {
        TimelineView(.animation(minimumInterval: 1/60)) { context in
            WaveShape(
                phase: phase,
                progress: progress,
                tempo: tempo,
                time: context.date.timeIntervalSince1970,
                layerOffset: layerOffset
            )
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

struct WaveShape: Shape {
    let phase: RepPhase
    var progress: Double
    let tempo: Tempo
    let time: TimeInterval
    let layerOffset: Double
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        let centerY = height / 2
        
        // Base wave parameters
        let waveFrequency: CGFloat = 0.015
        let baseAmplitude: CGFloat = 40
        
        // Adjust amplitude and frequency based on phase
        let amplitude: CGFloat
        let frequency: CGFloat
        let waveSpeed: CGFloat
        
        switch phase {
        case .eccentric:
            // Descending wave - slower, larger amplitude
            amplitude = baseAmplitude * (1.0 + CGFloat(progress) * 0.5)
            frequency = waveFrequency * 0.8
            waveSpeed = 1.5
        case .pauseBottom:
            // Flat line with slight oscillation
            amplitude = baseAmplitude * 0.3
            frequency = waveFrequency * 0.5
            waveSpeed = 0.5
        case .concentric:
            // Ascending wave - faster, pulsing
            amplitude = baseAmplitude * (1.0 + sin(CGFloat(progress) * .pi * 4) * 0.3)
            frequency = waveFrequency * 1.2
            waveSpeed = 2.5
        case .pauseTop:
            // Flat line with slight oscillation
            amplitude = baseAmplitude * 0.3
            frequency = waveFrequency * 0.5
            waveSpeed = 0.5
        }
        
        // Calculate vertical offset based on phase and progress
        let verticalOffset: CGFloat
        switch phase {
        case .eccentric:
            // Move down as progress increases
            verticalOffset = centerY + CGFloat(progress) * height * 0.2
        case .pauseBottom:
            // Stay at bottom
            verticalOffset = centerY + height * 0.2
        case .concentric:
            // Move up as progress increases
            verticalOffset = centerY - CGFloat(progress) * height * 0.2
        case .pauseTop:
            // Stay at top
            verticalOffset = centerY - height * 0.2
        }
        
        // Create smooth sine wave
        path.move(to: CGPoint(x: 0, y: verticalOffset))
        
        let step: CGFloat = 2.0
        for x in stride(from: step, through: width, by: step) {
            // Combine phase-based wave with time-based animation
            let phaseWave = sin((x * frequency) + (CGFloat(time) * waveSpeed) + CGFloat(layerOffset))
            let progressWave = sin((x * frequency * 2) + (CGFloat(progress) * .pi * 2) + CGFloat(layerOffset))
            
            // Blend waves for smoother animation
            let combinedWave = phaseWave * 0.7 + progressWave * 0.3
            
            let y = verticalOffset + combinedWave * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        return path
    }
    
    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }
}

#Preview {
    ActiveRepView(
        session: RepSession(
            exerciseId: UUID(),
            exerciseName: "Bicep Curl",
            tempo: Tempo(),
            targetReps: 12
        )
    )
}
