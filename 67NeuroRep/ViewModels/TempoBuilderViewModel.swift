//
//  TempoBuilderViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class TempoBuilderViewModel: ObservableObject {
    @Published var tempo: Tempo
    @Published var previewPhase: RepPhase = .eccentric
    @Published var previewProgress: Double = 0.0
    
    private var previewTimer: Timer?
    
    init(initialTempo: Tempo = Tempo()) {
        self.tempo = initialTempo
    }
    
    func startPreview() {
        stopPreview()
        previewPhase = .eccentric
        previewProgress = 0.0
        animatePreview()
    }
    
    func stopPreview() {
        previewTimer?.invalidate()
        previewTimer = nil
        previewProgress = 0.0
    }
    
    private func animatePreview() {
        let totalDuration = tempo.totalDuration
        var elapsed: Double = 0.0
        
        previewTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            elapsed += 0.05
            
            if elapsed <= self.tempo.eccentric {
                self.previewPhase = .eccentric
                self.previewProgress = elapsed / self.tempo.eccentric
            } else if elapsed <= self.tempo.eccentric + self.tempo.pauseBottom {
                self.previewPhase = .pauseBottom
                self.previewProgress = (elapsed - self.tempo.eccentric) / self.tempo.pauseBottom
            } else if elapsed <= self.tempo.eccentric + self.tempo.pauseBottom + self.tempo.concentric {
                self.previewPhase = .concentric
                self.previewProgress = (elapsed - self.tempo.eccentric - self.tempo.pauseBottom) / self.tempo.concentric
            } else if elapsed <= totalDuration {
                self.previewPhase = .pauseTop
                self.previewProgress = (elapsed - self.tempo.eccentric - self.tempo.pauseBottom - self.tempo.concentric) / self.tempo.pauseTop
            } else {
                self.stopPreview()
                // Restart preview
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.startPreview()
                }
            }
        }
    }
}
