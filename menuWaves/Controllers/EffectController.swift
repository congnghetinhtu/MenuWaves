//
//  EffectController.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

class EffectController {
    // Animation components - initialized lazily for better memory usage
    let waveAnimator = WaveAnimator()
    let allyAnimator = AllyAnimator()
    let galaxyRenderer = GalaxyRenderer()
    
    // Battery monitor reference - weak to avoid retain cycles
    weak var batteryMonitor: BatteryMonitor?
    
    // Update custom text
    func updateCustomText(firstText: String, secondText: String) {
        allyAnimator.updateCustomText(firstText: firstText, secondText: secondText)
    }
    
    // Timing control - using weak references to avoid retain cycles
    private var effectTimer: Timer?
    private var effectElapsed: TimeInterval = 0
    
    // Main animation timer - using weak references
    private var timer: Timer?
    
    // State tracking - removed unnecessary state variables
    weak var delegate: EffectControllerDelegate?
    
    func start(size: NSSize) {
        galaxyRenderer.initialize(size: size)
        
        // Setup callback for ally animator using weak self to avoid retain cycles
        allyAnimator.onUpdate = { [weak self] in
            self?.delegate?.effectControllerDidUpdate()
        }
        
        // Setup main animation timer - optimized refresh rate detection
        let refreshRate: Double = {
            if let screen = NSScreen.main,
               screen.maximumFramesPerSecond > 0 {
                return Double(screen.maximumFramesPerSecond)
            }
            return 60.0 // Default fallback
        }()
        
        let frameInterval = 1.0 / refreshRate
        
        timer = Timer.scheduledTimer(withTimeInterval: frameInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            self.waveAnimator.update()
            self.galaxyRenderer.updateParticles(size: size)
            
            // Always update icon so galaxy and particles don't freeze
            // Especially important when ally animation is running
            self.delegate?.effectControllerDidUpdate()
        }
        
        // Setup effect cycle timer (30s/2s cycle)
        setupEffectCycle()
    }
    
    private func setupEffectCycle() {
        effectElapsed = 0
        waveAnimator.isWaveActive = true
        waveAnimator.isReversing = false
        
        // Notify battery monitor that wave animation is active
        batteryMonitor?.setWaveAnimationActive(true)
        
        effectTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { 
                timer.invalidate()
                return 
            }
            
            self.effectElapsed += 1.0
            
            if self.waveAnimator.isWaveActive && self.effectElapsed >= 30 {
                self.waveAnimator.isWaveActive = false
                self.waveAnimator.startReversing()
                self.allyAnimator.startAllyAnimation()
                
                // Notify battery monitor that wave animation is no longer active
                self.batteryMonitor?.setWaveAnimationActive(false)
                
                // Reset after ally animation completes - using weak self
                DispatchQueue.main.asyncAfter(deadline: .now() + 14.0) { [weak self] in
                    self?.resetCycle()
                }
            }
        }
    }
    
    private func resetCycle() {
        allyAnimator.reset()
        waveAnimator.reset()
        effectElapsed = 0
        waveAnimator.isWaveActive = true
        waveAnimator.isReversing = false
        
        // Notify battery monitor that wave animation is active again
        batteryMonitor?.setWaveAnimationActive(true)
    }
    
    func cleanup() {
        timer?.invalidate()
        effectTimer?.invalidate()
        allyAnimator.reset()
        timer = nil
        effectTimer = nil
    }
}

protocol EffectControllerDelegate: AnyObject {
    func effectControllerDidUpdate()
}
