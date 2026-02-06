//
//  SettingsView.swift
//  67NeuroRep
//
//  Created by Роман Главацкий on 23.01.2026.
//

import SwiftUI
import StoreKit
import UIKit

struct SettingsView: View {
    @StateObject private var settings = AppSettings.shared
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.nrBackground
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Audio Settings
                        audioSettingsSection
                        
                        // General Settings
                        generalSettingsSection
                        
                        // App Info
                        appInfoSection
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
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
    
    private var audioSettingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Audio Settings")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            VStack(spacing: 16) {
                // Voice Type
                SettingRow(
                    title: "Voice Type",
                    content: {
                        Picker("Voice Type", selection: $settings.voiceType) {
                            ForEach(VoiceType.allCases, id: \.self) { type in
                                Text(type.rawValue).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                )
                
                // Audio Enabled
                SettingRow(
                    title: "Audio Guidance",
                    content: {
                        Toggle("", isOn: $settings.audioEnabled)
                    }
                )
                
                // Volume
                SettingRow(
                    title: "Volume",
                    content: {
                        VStack {
                            Slider(value: $settings.audioVolume, in: 0...1)
                            Text("\(Int(settings.audioVolume * 100))%")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                )
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }
    
    private var generalSettingsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("General Settings")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            VStack(spacing: 16) {
                // Weight Unit
                SettingRow(
                    title: "Weight Unit",
                    content: {
                        Picker("Weight Unit", selection: $settings.weightUnit) {
                            ForEach(WeightUnit.allCases, id: \.self) { unit in
                                Text(unit.displayName).tag(unit)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                )
                
                // Default Rest Time
                SettingRow(
                    title: "Default Rest Time",
                    content: {
                        Stepper(value: $settings.defaultRestTime, in: 0...300, step: 15) {
                            Text("\(settings.defaultRestTime)s")
                                .font(.headline)
                        }
                    }
                )
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }
    
    private var appInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("About")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
            
            VStack(spacing: 0) {
                SettingsButtonRow(
                    title: "Rate Us",
                    icon: "star.fill",
                    color: .yellow
                ) {
                    rateApp()
                }
                
                Divider()
                    .padding(.leading)
                
                SettingsButtonRow(
                    title: "Privacy Policy",
                    icon: "lock.shield.fill",
                    color: .nrControlPhase
                ) {
                    openPrivacyPolicy()
                }
                
                Divider()
                    .padding(.leading)
                
                SettingsButtonRow(
                    title: "Terms of Service",
                    icon: "doc.text.fill",
                    color: .nrPeakFocus
                ) {
                    openTermsOfService()
                }
            }
            .background(Color.white)
            .cornerRadius(12)
        }
    }
    
    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
    
    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/ceb83dab-81bd-4fdb-84b4-e704ed3921b6") {
            UIApplication.shared.open(url)
        }
    }
    
    private func openTermsOfService() {
        if let url = URL(string: "https://www.termsfeed.com/live/1be0b679-9e3c-4d63-b731-4001d1bb01bf") {
            UIApplication.shared.open(url)
        }
    }
}

struct SettingsButtonRow: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: 24)
                
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SettingRow<Content: View>: View {
    let title: String
    let content: () -> Content
    
    var body: some View {
        HStack {
            Text(title)
                .font(.headline)
            Spacer()
            content()
        }
    }
}

#Preview {
    SettingsView()
}
