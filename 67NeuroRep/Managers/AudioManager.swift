//
//  AudioManager.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import AVFoundation
import Combine

enum VoiceType: String, CaseIterable {
    case male = "Male"
    case female = "Female"
}

class AudioManager: ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var voiceType: VoiceType = .male
    @Published var isEnabled: Bool = true
    @Published var volume: Double = 0.8
    
    init() {
        let settings = AppSettings.shared
        self.voiceType = settings.voiceType
        self.isEnabled = settings.audioEnabled
        self.volume = settings.audioVolume
    }
    
    private var voice: AVSpeechSynthesisVoice {
        let voices = AVSpeechSynthesisVoice.speechVoices()
        let preferredLanguage = voiceType == .male ? "en-US" : "en-GB"
        
        // Try to find a suitable voice
        if let voice = voices.first(where: { $0.language == preferredLanguage }) {
            return voice
        }
        
        // Fallback to default
        return AVSpeechSynthesisVoice(language: "en-US") ?? AVSpeechSynthesisVoice()
    }
    
    func speak(_ text: String, priority: Bool = false) {
        guard isEnabled else { return }
        
        if priority {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = 0.45
        utterance.pitchMultiplier = 1.0
        utterance.volume = Float(volume)
        
        synthesizer.speak(utterance)
    }
    
    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    func getPhasePrompt(for phase: RepPhase, progress: Double = 0.0) -> String {
        switch phase {
        case .eccentric:
            if progress < 0.3 {
                return "Begin... control the descent..."
            } else if progress < 0.7 {
                return "Slower... feel the stretch..."
            } else {
                return "Almost there... maintain control..."
            }
        case .pauseBottom:
            return "Pause... breathe... feel the tension..."
        case .concentric:
            if progress < 0.3 {
                return "And now... STRONG CONTRACTION!"
            } else if progress < 0.7 {
                return "Hold it... squeeze..."
            } else {
                return "Push through... maximum tension..."
            }
        case .pauseTop:
            return "Top... relax... prepare for next rep..."
        }
    }
}
