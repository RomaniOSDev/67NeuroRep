//
//  PhaseIndicatorView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct PhaseIndicatorView: View {
    let phase: RepPhase
    let progress: Double
    
    @State private var rotationAngle: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var pulseOpacity: Double = 0.3
    
    var body: some View {
        ZStack {
            // Outer ring with rotation for control phase
            Circle()
                .stroke(
                    phaseColor,
                    lineWidth: 4
                )
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(phase == .eccentric ? rotationAngle : 0))
            
            // Progress ring (shows phase progress)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    phaseColor,
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.05), value: progress)
            
            // Rotating segments for control phase (eccentric)
            if phase == .eccentric {
                ForEach(0..<8, id: \.self) { index in
                    Circle()
                        .fill(phaseColor.opacity(0.6))
                        .frame(width: 6, height: 6)
                        .offset(y: -100)
                        .rotationEffect(.degrees(Double(index) * 45 + rotationAngle))
                }
            }
            
            // Inner circle with pulse animation for peak focus phase
            Circle()
                .fill(phaseColor.opacity(pulseOpacity))
                .frame(width: innerCircleSize, height: innerCircleSize)
                .scaleEffect(pulseScale)
            
            // Additional glow ring for concentric phase
            if phase == .concentric {
                Circle()
                    .stroke(
                        phaseColor.opacity(pulseOpacity * 0.5),
                        lineWidth: 2
                    )
                    .frame(width: innerCircleSize + 20, height: innerCircleSize + 20)
                    .scaleEffect(pulseScale * 1.1)
            }
        }
        .onAppear {
            startAnimations()
        }
        .onChange(of: phase) { newPhase in
            startAnimations()
        }
    }
    
    private var phaseColor: Color {
        switch phase {
        case .eccentric:
            return Color.nrControlPhase
        case .concentric:
            return Color.nrPeakFocus
        default:
            return Color.nrPause
        }
    }
    
    private var innerCircleSize: CGFloat {
        switch phase {
        case .concentric:
            return 160
        case .eccentric:
            return 140
        default:
            return 140
        }
    }
    
    private func startAnimations() {
        switch phase {
        case .eccentric:
            // Infinite rotation animation for control phase
            startRotationAnimation()
            
        case .concentric:
            // Pulsation animation for peak focus phase
            startPulseAnimation()
            
        default:
            // Reset animations for pause phases
            stopAnimations()
        }
    }
    
    private func startRotationAnimation() {
        // Stop pulse animation immediately
        pulseScale = 1.0
        pulseOpacity = 0.0
        
        // Reset rotation angle
        rotationAngle = 0
        
        // Start infinite smooth rotation (counter-clockwise for control phase)
        // Use a longer duration for smoother rotation
        let rotationAnimation = Animation.linear(duration: 4.0).repeatForever(autoreverses: false)
        withAnimation(rotationAnimation) {
            rotationAngle = -360
        }
    }
    
    private func startPulseAnimation() {
        // Stop rotation immediately
        rotationAngle = 0
        
        // Reset to initial state
        pulseScale = 1.0
        pulseOpacity = 0.3
        
        // Start pulsing with scale and opacity - more pronounced effect
        let pulseAnimation = Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)
        withAnimation(pulseAnimation) {
            pulseScale = 1.2
            pulseOpacity = 0.6
        }
    }
    
    private func stopAnimations() {
        // Smoothly stop all animations for pause phases
        withAnimation(.easeOut(duration: 0.3)) {
            rotationAngle = 0
            pulseScale = 1.0
            pulseOpacity = 0.0
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        PhaseIndicatorView(phase: .eccentric, progress: 0.5)
        PhaseIndicatorView(phase: .concentric, progress: 0.5)
    }
    .padding()
    .background(Color.nrBackground)
}
