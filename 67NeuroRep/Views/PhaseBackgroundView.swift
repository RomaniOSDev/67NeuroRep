//
//  PhaseBackgroundView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI

struct PhaseBackgroundView: View {
    let phase: RepPhase
    let progress: Double
    
    @State private var animatedProgress: Double = 0.0
    
    var body: some View {
        ZStack {
            // Base background color with smooth transition
            baseBackgroundColor
                .ignoresSafeArea()
            
            // Gradient overlay for contraction phases
            if phase == .concentric || phase == .eccentric {
                gradientOverlay
                    .ignoresSafeArea()
                
                // Additional radial gradient for depth
                radialGradientOverlay
                    .ignoresSafeArea()
            }
            
            // Particle effects for peak focus phase
            if phase == .concentric {
                particleEffect
                    .ignoresSafeArea()
            }
            
            // Subtle particles for control phase
            if phase == .eccentric {
                controlParticleEffect
                    .ignoresSafeArea()
            }
        }
        .onChange(of: phase) { newPhase in
            withAnimation(.easeInOut(duration: 0.5)) {
                animatedProgress = 0.0
            }
        }
        .onChange(of: progress) { newValue in
            withAnimation(.linear(duration: 0.1)) {
                animatedProgress = newValue
            }
        }
    }
    
    private var baseBackgroundColor: some View {
        ZStack {
            // Base color
            Color.nrBackground
            
            // Overlay color based on phase
            switch phase {
            case .eccentric:
                Color.nrControlPhase
                    .opacity(min(animatedProgress * 1.2, 1.0))
            case .pauseBottom:
                Color.nrControlPhase
                    .opacity(1.0 - animatedProgress)
            case .concentric:
                Color.nrPeakFocus
                    .opacity(min(animatedProgress * 1.2, 1.0))
            case .pauseTop:
                Color.nrPeakFocus
                    .opacity(1.0 - animatedProgress)
            }
        }
    }
    
    private var gradientOverlay: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                phase == .concentric ? Color.nrPeakFocus.opacity(0.4) : Color.nrControlPhase.opacity(0.4),
                Color.clear,
                phase == .concentric ? Color.nrPeakFocus.opacity(0.15) : Color.nrControlPhase.opacity(0.15)
            ]),
            startPoint: phase == .concentric ? .topLeading : .bottomLeading,
            endPoint: phase == .concentric ? .bottomTrailing : .topTrailing
        )
        .opacity(0.6 + sin(animatedProgress * .pi * 2) * 0.2)
    }
    
    private var radialGradientOverlay: some View {
        RadialGradient(
            gradient: Gradient(colors: [
                phase == .concentric ? Color.nrPeakFocus.opacity(0.2) : Color.nrControlPhase.opacity(0.2),
                Color.clear
            ]),
            center: .center,
            startRadius: 50,
            endRadius: 400
        )
        .opacity(0.4 + sin(animatedProgress * .pi * 2) * 0.15)
    }
    
    private var particleEffect: some View {
        TimelineView(.animation(minimumInterval: 1/60)) { context in
            ParticleCanvas(
                time: context.date.timeIntervalSince1970,
                progress: animatedProgress,
                color: Color.nrPeakFocus
            )
        }
    }
    
    private var controlParticleEffect: some View {
        TimelineView(.animation(minimumInterval: 1/60)) { context in
            ParticleCanvas(
                time: context.date.timeIntervalSince1970,
                progress: animatedProgress,
                color: Color.nrControlPhase,
                particleCount: 15,
                speed: 0.2
            )
        }
    }
}

struct ParticleCanvas: View {
    let time: TimeInterval
    let progress: Double
    let color: Color
    let particleCount: Int
    let speed: Double
    
    init(time: TimeInterval, progress: Double, color: Color = Color.nrPeakFocus, particleCount: Int = 30, speed: Double = 0.3) {
        self.time = time
        self.progress = progress
        self.color = color
        self.particleCount = particleCount
        self.speed = speed
    }
    
    var body: some View {
        Canvas { context, size in
            let baseRadius: CGFloat = 2
            let maxRadius: CGFloat = 6
            let centerX = size.width / 2
            let centerY = size.height / 2
            
            // Outer ring particles
            for i in 0..<particleCount {
                let normalizedIndex = Double(i) / Double(particleCount)
                let angle = normalizedIndex * .pi * 2 + (time * speed)
                let baseDistance = min(size.width, size.height) * 0.35
                let distance = baseDistance + sin(time * 0.8 + normalizedIndex * .pi * 4) * baseDistance * 0.15
                
                let x = centerX + cos(angle) * distance
                let y = centerY + sin(angle) * distance
                
                let pulsePhase = time * 2 + normalizedIndex * .pi * 4
                let radius = baseRadius + sin(pulsePhase) * (maxRadius - baseRadius) * 0.5
                let opacity = 0.2 + sin(time * 1.5 + normalizedIndex * .pi * 2) * 0.15
                
                var path = Path()
                path.addEllipse(in: CGRect(
                    x: x - radius,
                    y: y - radius,
                    width: radius * 2,
                    height: radius * 2
                ))
                
                // Add glow effect
                context.fill(
                    path,
                    with: .color(color.opacity(opacity))
                )
            }
            
            // Inner particles (smaller, faster) - only for peak focus
            if particleCount >= 20 {
                for i in 0..<(particleCount / 2) {
                    let normalizedIndex = Double(i) / Double(particleCount / 2)
                    let angle = normalizedIndex * .pi * 2 - (time * speed * 1.5)
                    let baseDistance = min(size.width, size.height) * 0.2
                    let distance = baseDistance + cos(time * 1.2 + normalizedIndex * .pi * 3) * baseDistance * 0.2
                    
                    let x = centerX + cos(angle) * distance
                    let y = centerY + sin(angle) * distance
                    
                    let radius = baseRadius * 0.6
                    let opacity = 0.15 + sin(time * 2 + normalizedIndex * .pi * 3) * 0.1
                    
                    var path = Path()
                    path.addEllipse(in: CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius * 2
                    ))
                    
                    context.fill(
                        path,
                        with: .color(color.opacity(opacity))
                    )
                }
            }
        }
    }
}

#Preview {
    PhaseBackgroundView(phase: .concentric, progress: 0.5)
}
