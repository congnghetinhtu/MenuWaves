//
//  WaveAnimator.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

class WaveAnimator {
    // MARK: - Constants
    private enum AnimationConstants {
        static let initialDrawSpeed: CGFloat = 0.03
        static let baseFrequency: CGFloat = 2.2
        static let baseAmplitude: CGFloat = 6
        static let basePhaseSpeed: CGFloat = 0.06
        static let frequencyRange: ClosedRange<CGFloat> = 2.8...4.2
        static let phaseSpeedRange: ClosedRange<CGFloat> = 0.03...0.12
        static let randomChangeInterval: ClosedRange<Double> = 2.0...4.0
    }
    
    // MARK: - Wave Properties
    private(set) var phase: CGFloat = 0
    private(set) var drawProgress: CGFloat = 0
    private var initialDrawSpeed: CGFloat = AnimationConstants.initialDrawSpeed
    private(set) var frequency: CGFloat = AnimationConstants.baseFrequency
    private var baseAmplitude: CGFloat = AnimationConstants.baseAmplitude
    private(set) var amplitude: CGFloat = AnimationConstants.baseAmplitude
    private var phaseSpeed: CGFloat = AnimationConstants.basePhaseSpeed
    
    // MARK: - Timing Control
    private var lastFrequencyChange: TimeInterval = 0
    private var lastPhaseSpeedChange: TimeInterval = 0
    
    // MARK: - State
    var isWaveActive: Bool = true
    var isReversing: Bool = false
    
    // MARK: - Public Methods
    func update() {
        updatePhase()
        updateAmplitude()
        updateDrawProgress()
        updateRandomParameters()
    }
    
    func reset() {
        drawProgress = 0
        isReversing = false
        // Don't reset phase so galaxy and particles continue running smoothly
    }
    
    func startReversing() {
        isReversing = true
    }
    
    // MARK: - Private Methods
    private func updatePhase() {
        // Phase is always updated so galaxy and particles don't stop
        phase += phaseSpeed + 0.02 * sin(phase * 0.5)
    }
    
    private func updateAmplitude() {
        amplitude = baseAmplitude + 0.8 * sin(phase * 0.3)
    }
    
    private func updateDrawProgress() {
        // Gradually increase drawing speed as drawProgress increases
        let speed = initialDrawSpeed * (0.7 + 0.7 * pow(drawProgress, 1.5))
        
        if isReversing {
            drawProgress -= speed * (1 - pow(1 - drawProgress, 2.2))
            if drawProgress < 0 { 
                drawProgress = 0 
            }
        } else {
            if drawProgress < 1 {
                drawProgress += speed * (1 - pow(drawProgress, 2.2))
                if drawProgress > 1 { 
                    drawProgress = 1 
                }
            }
        }
    }
    
    private func updateRandomParameters() {
        // When the first segment is drawn, make wave frequency and movement speed change randomly
        guard drawProgress >= 1 else { return }
        
        let now = CACurrentMediaTime()
        
        if now - lastFrequencyChange > Double.random(in: AnimationConstants.randomChangeInterval) {
            frequency = CGFloat.random(in: AnimationConstants.frequencyRange)
            lastFrequencyChange = now
        }
        
        if now - lastPhaseSpeedChange > Double.random(in: AnimationConstants.randomChangeInterval) {
            phaseSpeed = CGFloat.random(in: AnimationConstants.phaseSpeedRange)
            lastPhaseSpeedChange = now
        }
    }
}
