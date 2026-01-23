//
//  RecoveryView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI
import Combine

struct RecoveryView: View {
    let restTime: Int
    let onComplete: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var timer = RestTimer()
    @State private var showingStretches = false
    
    init(restTime: Int = 60, onComplete: @escaping () -> Void) {
        self.restTime = restTime
        self.onComplete = onComplete
    }
    
    var body: some View {
        ZStack {
            Color.nrBackground
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Timer display
                VStack(spacing: 16) {
                    Text("Rest Time")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                            .frame(width: 200, height: 200)
                        
                        Circle()
                            .trim(from: 0, to: timer.progress)
                            .stroke(
                                Color.nrPeakFocus,
                                style: StrokeStyle(lineWidth: 20, lineCap: .round)
                            )
                            .frame(width: 200, height: 200)
                            .rotationEffect(.degrees(-90))
                            .animation(.linear, value: timer.progress)
                        
                        Text("\(timer.remainingSeconds)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.nrPeakFocus)
                    }
                    
                    Text("seconds")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                // Breathing guide
                breathingGuide
                
                // Stretches button
                Button(action: {
                    showingStretches = true
                }) {
                    HStack {
                        Image(systemName: "figure.flexibility")
                        Text("Stretching Exercises")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.nrControlPhase)
                    .cornerRadius(12)
                }
                
                // Control buttons
                HStack(spacing: 20) {
                    if timer.isRunning {
                        Button(action: {
                            timer.pause()
                        }) {
                            Image(systemName: "pause.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.nrControlPhase)
                                .clipShape(Circle())
                        }
                    } else {
                        Button(action: {
                            timer.resume()
                        }) {
                            Image(systemName: "play.fill")
                                .font(.title2)
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.nrPeakFocus)
                                .clipShape(Circle())
                        }
                    }
                    
                    Button(action: {
                        timer.skip()
                        onComplete()
                    }) {
                        Text("Skip")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(Color.nrPause)
                            .cornerRadius(25)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            timer.start(duration: restTime) {
                onComplete()
            }
        }
        .onDisappear {
            timer.stop()
        }
        .sheet(isPresented: $showingStretches) {
            StretchingExercisesView()
        }
    }
    
    private var breathingGuide: some View {
        VStack(spacing: 12) {
            Text("Breathe")
                .font(.headline)
            
            HStack(spacing: 20) {
                Circle()
                    .fill(Color.nrPeakFocus.opacity(0.3))
                    .frame(width: 60, height: 60)
                    .scaleEffect(timer.breathingScale)
                    .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: timer.breathingScale)
                
                Text("Inhale... Exhale...")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

class RestTimer: ObservableObject {
    @Published var remainingSeconds: Int = 0
    @Published var progress: Double = 0.0
    @Published var isRunning: Bool = false
    @Published var breathingScale: CGFloat = 1.0
    
    private var timer: Timer?
    private var totalDuration: Int = 0
    private var onComplete: (() -> Void)?
    
    func start(duration: Int, onComplete: @escaping () -> Void) {
        self.totalDuration = duration
        self.remainingSeconds = duration
        self.progress = 0.0
        self.isRunning = true
        self.onComplete = onComplete
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.remainingSeconds > 0 {
                self.remainingSeconds -= 1
                self.progress = 1.0 - (Double(self.remainingSeconds) / Double(self.totalDuration))
                self.breathingScale = self.remainingSeconds % 4 < 2 ? 1.2 : 0.8
            } else {
                self.stop()
                self.onComplete?()
            }
        }
    }
    
    func pause() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    func resume() {
        guard !isRunning && remainingSeconds > 0 else { return }
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.remainingSeconds > 0 {
                self.remainingSeconds -= 1
                self.progress = 1.0 - (Double(self.remainingSeconds) / Double(self.totalDuration))
                self.breathingScale = self.remainingSeconds % 4 < 2 ? 1.2 : 0.8
            } else {
                self.stop()
                self.onComplete?()
            }
        }
    }
    
    func skip() {
        stop()
    }
    
    func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}

struct StretchingExercisesView: View {
    @Environment(\.dismiss) private var dismiss
    
    let stretches = [
        ("Shoulder Roll", "Roll your shoulders forward and backward"),
        ("Neck Stretch", "Gently tilt your head to each side"),
        ("Arm Stretch", "Reach across your body and hold"),
        ("Hip Flexor", "Step forward into a lunge position")
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(stretches, id: \.0) { stretch in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(stretch.0)
                                    .font(.headline)
                                Text(stretch.1)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Stretching")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    RecoveryView(restTime: 60) {
        print("Complete")
    }
}
