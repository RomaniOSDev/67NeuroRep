//
//  ActiveRepViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class ActiveRepViewModel: ObservableObject {
    @Published var session: RepSession
    @Published var currentPhase: RepPhase = .eccentric
    @Published var phaseProgress: Double = 0.0
    @Published var currentRep: Int = 0
    @Published var isPaused: Bool = false
    
    var canStartNextRep: Bool {
        tempoTimer.canStartNextRep && session.completedReps < session.targetReps
    }
    
    private let tempoTimer = TempoTimer()
    private let audioManager = AudioManager()
    private var cancellables = Set<AnyCancellable>()
    private let settings = AppSettings.shared
    
    var onSessionComplete: ((RepSession) -> Void)?
    
    init(session: RepSession) {
        self.session = session
        setupBindings()
    }
    
    private func setupBindings() {
        tempoTimer.$currentPhase
            .assign(to: &$currentPhase)
        
        tempoTimer.$phaseProgress
            .assign(to: &$phaseProgress)
        
        tempoTimer.$currentRep
            .assign(to: &$currentRep)
        
        tempoTimer.$isPaused
            .assign(to: &$isPaused)
        
        // Sync audio manager with settings
        settings.$voiceType
            .sink { [weak self] value in
                self?.audioManager.voiceType = value
            }
            .store(in: &cancellables)
        
        settings.$audioEnabled
            .sink { [weak self] value in
                self?.audioManager.isEnabled = value
            }
            .store(in: &cancellables)
        
        settings.$audioVolume
            .sink { [weak self] value in
                self?.audioManager.volume = value
            }
            .store(in: &cancellables)
        
        tempoTimer.onPhaseChange = { [weak self] phase in
            guard let self = self else { return }
            let prompt = self.audioManager.getPhasePrompt(for: phase, progress: 0.0)
            self.audioManager.speak(prompt, priority: true)
        }
        
        tempoTimer.onRepComplete = { [weak self] in
            guard let self = self else { return }
            var updatedSession = self.session
            updatedSession.completedReps += 1
            self.session = updatedSession
            
            // Stop the timer if we've reached the target
            if updatedSession.completedReps >= updatedSession.targetReps {
                self.tempoTimer.stop()
                self.completeSession()
            }
        }
    }
    
    func start() {
        tempoTimer.start(tempo: session.tempo, targetReps: session.targetReps)
        audioManager.speak("Starting... focus on the connection between mind and muscle.")
    }
    
    func pause() {
        tempoTimer.pause()
        audioManager.stopSpeaking()
    }
    
    func resume() {
        tempoTimer.resume()
    }
    
    func nextRep() {
        // Only allow next rep if we haven't reached the target
        guard session.completedReps < session.targetReps else {
            return
        }
        tempoTimer.nextRep()
    }
    
    func finishExercise() {
        // Mark current rep as complete if in progress
        if currentRep > 0 && session.completedReps < session.targetReps {
            var updatedSession = session
            updatedSession.completedReps = session.targetReps
            session = updatedSession
        }
        completeSession()
    }
    
    func stop() {
        tempoTimer.stop()
        audioManager.stopSpeaking()
    }
    
    private func completeSession() {
        tempoTimer.stop()
        audioManager.speak("Session complete. Great work!")
        var completedSession = session
        completedSession.endTime = Date()
        session = completedSession
        onSessionComplete?(completedSession)
    }
    
    deinit {
        tempoTimer.stop()
        audioManager.stopSpeaking()
    }
}
