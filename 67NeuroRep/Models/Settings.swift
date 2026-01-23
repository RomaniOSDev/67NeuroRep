//
//  Settings.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    @Published var voiceType: VoiceType {
        didSet {
            UserDefaults.standard.set(voiceType.rawValue, forKey: "voiceType")
        }
    }
    
    @Published var audioVolume: Double {
        didSet {
            UserDefaults.standard.set(audioVolume, forKey: "audioVolume")
        }
    }
    
    @Published var audioEnabled: Bool {
        didSet {
            UserDefaults.standard.set(audioEnabled, forKey: "audioEnabled")
        }
    }
    
    @Published var weightUnit: WeightUnit {
        didSet {
            UserDefaults.standard.set(weightUnit.rawValue, forKey: "weightUnit")
        }
    }
    
    @Published var defaultRestTime: Int {
        didSet {
            UserDefaults.standard.set(defaultRestTime, forKey: "defaultRestTime")
        }
    }
    
    private init() {
        // Load saved settings
        if let voiceTypeRaw = UserDefaults.standard.string(forKey: "voiceType"),
           let voiceType = VoiceType(rawValue: voiceTypeRaw) {
            self.voiceType = voiceType
        } else {
            self.voiceType = .male
        }
        
        self.audioVolume = UserDefaults.standard.object(forKey: "audioVolume") as? Double ?? 0.8
        self.audioEnabled = UserDefaults.standard.object(forKey: "audioEnabled") as? Bool ?? true
        
        let savedRestTime = UserDefaults.standard.integer(forKey: "defaultRestTime")
        self.defaultRestTime = savedRestTime == 0 ? 60 : savedRestTime
        
        if let unitRaw = UserDefaults.standard.string(forKey: "weightUnit"),
           let unit = WeightUnit(rawValue: unitRaw) {
            self.weightUnit = unit
        } else {
            self.weightUnit = .kg
        }
    }
}

enum WeightUnit: String, Codable, CaseIterable {
    case kg = "kg"
    case lbs = "lbs"
    
    var displayName: String {
        return rawValue.uppercased()
    }
}
