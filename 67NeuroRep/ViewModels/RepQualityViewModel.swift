//
//  RepQualityViewModel.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import Foundation
import Combine

class RepQualityViewModel: ObservableObject {
    @Published var muscleFeeling: Int = 3
    @Published var controlLevel: Int = 3
    @Published var distractions: String = ""
    @Published var qualityHistory: [RepQuality] = []
    
    private let session: RepSession
    
    init(session: RepSession) {
        self.session = session
        loadHistory()
    }
    
    var neuroScore: Double {
        (Double(muscleFeeling) * 2.0 + Double(controlLevel) * 1.0) / 3.0
    }
    
    func saveQuality() {
        let quality = RepQuality(
            sessionId: session.id,
            muscleFeeling: muscleFeeling,
            controlLevel: controlLevel,
            distractions: distractions
        )
        
        // Save session and quality
        DataManager.shared.saveSession(session)
        DataManager.shared.saveQuality(quality)
        
        qualityHistory.append(quality)
        loadHistory()
    }
    
    private func loadHistory() {
        qualityHistory = DataManager.shared.loadQualities()
            .filter { $0.sessionId == session.id }
    }
    
    var averageNeuroScore: Double {
        guard !qualityHistory.isEmpty else { return 0.0 }
        return qualityHistory.map { $0.neuroScore }.reduce(0, +) / Double(qualityHistory.count)
    }
}
