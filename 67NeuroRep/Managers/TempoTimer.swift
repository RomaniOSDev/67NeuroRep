//
//  TempoTimer.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class TempoTimer: ObservableObject {
    @Published var currentPhase: RepPhase = .eccentric
    @Published var phaseProgress: Double = 0.0
    @Published var currentRep: Int = 0
    @Published var isRunning: Bool = false
    @Published var isPaused: Bool = false
    
    private var tempo: Tempo = Tempo()
    private var targetReps: Int = 0
    private var timer: Timer?
    
    var canStartNextRep: Bool {
        currentRep < targetReps
    }
    private var phaseStartTime: Date?
    private var pausedElapsed: Double = 0.0
    private var currentPhaseDuration: Double = 0.0
    private var cancellables = Set<AnyCancellable>()
    
    var onPhaseChange: ((RepPhase) -> Void)?
    var onRepComplete: (() -> Void)?
    
    func start(tempo: Tempo, targetReps: Int) {
        self.tempo = tempo
        self.targetReps = targetReps
        self.currentRep = 0
        self.isRunning = true
        self.isPaused = false
        startNextRep()
    }
    
    func pause() {
        guard !isPaused else { return }
        isPaused = true
        if let startTime = phaseStartTime {
            pausedElapsed = Date().timeIntervalSince(startTime)
        }
        timer?.invalidate()
        timer = nil
    }
    
    func resume() {
        guard isPaused else { return }
        isPaused = false
        if pausedElapsed > 0 {
            phaseStartTime = Date().addingTimeInterval(-pausedElapsed)
        } else {
            phaseStartTime = Date()
        }
        continueCurrentPhase()
    }
    
    func stop() {
        isRunning = false
        isPaused = false
        timer?.invalidate()
        timer = nil
        currentPhase = .eccentric
        phaseProgress = 0.0
    }
    
    func nextRep() {
        guard isRunning else { return }
        // Check if we've reached the target before starting next rep
        guard currentRep < targetReps else {
            stop()
            return
        }
        timer?.invalidate()
        startNextRep()
    }
    
    private func startNextRep() {
        // Only increment if we haven't reached the target
        guard currentRep < targetReps else {
            stop()
            return
        }
        currentRep += 1
        startPhase(.eccentric, duration: tempo.eccentric)
    }
    
    private func startPhase(_ phase: RepPhase, duration: Double) {
        currentPhase = phase
        phaseProgress = 0.0
        currentPhaseDuration = duration
        phaseStartTime = Date()
        pausedElapsed = 0.0
        
        onPhaseChange?(phase)
        
        if duration > 0 {
            continueCurrentPhase()
        } else {
            // Skip phase if duration is 0
            moveToNextPhase()
        }
    }
    
    private func continueCurrentPhase() {
        guard let startTime = phaseStartTime else { return }
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self, !self.isPaused else { return }
            
            let elapsed = Date().timeIntervalSince(startTime)
            self.phaseProgress = min(elapsed / self.currentPhaseDuration, 1.0)
            
            if elapsed >= self.currentPhaseDuration {
                self.moveToNextPhase()
            }
        }
    }
    
    private func moveToNextPhase() {
        timer?.invalidate()
        
        switch currentPhase {
        case .eccentric:
            startPhase(.pauseBottom, duration: tempo.pauseBottom)
        case .pauseBottom:
            startPhase(.concentric, duration: tempo.concentric)
        case .concentric:
            startPhase(.pauseTop, duration: tempo.pauseTop)
        case .pauseTop:
            // Rep is complete - notify first
            onRepComplete?()
            
            // Check if we've completed all target reps
            // currentRep is the rep we just completed
            // If we've reached the target, stop (don't start next rep)
            if currentRep >= targetReps {
                // Stop the timer - session is complete
                stop()
                return
            }
            
            // Continue to next rep only if we haven't reached the target
            if currentRep < targetReps {
                startNextRep()
            } else {
                stop()
            }
        }
    }
}
