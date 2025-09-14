//
//  BatteryMonitor.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit
import IOKit.ps

enum ChargingEasingType: CaseIterable {
    case linear
    case easeIn
    case easeOut
    case easeInOut
    case easeInBack
    case easeOutBack
}

class BatteryMonitor {
    // Battery monitoring properties - optimized for efficiency
    private var isCharging: Bool = false
    private var lastChargingState: Bool = false
    private var chargingEffectProgress: CGFloat = 0
    private var chargingEffectTimer: Timer?
    private var batteryMonitorTimer: Timer?
    private var shouldStopChargingLoop: Bool = false
    private var currentEasingType: ChargingEasingType = .linear
    
    // Visual effects properties
    private var chargingGlowIntensity: CGFloat = 0
    private var chargingPulsePhase: CGFloat = 0
    
    // Wave state tracking
    private var isWaveAnimationActive: Bool = true
    
    // Public accessors for readonly properties
    var chargingEffectProgress_public: CGFloat { chargingEffectProgress }
    var chargingGlowIntensity_public: CGFloat { chargingGlowIntensity }
    var chargingPulsePhase_public: CGFloat { chargingPulsePhase }
    var isCharging_public: Bool { isCharging }
    
    weak var delegate: BatteryMonitorDelegate?
    
    func setupBatteryMonitoring() {
        // Optimized battery monitoring - only check every 2 seconds instead of 1
        batteryMonitorTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            self.checkBatteryStatus()
        }
    }
    
    private func checkBatteryStatus() {
        // More efficient battery status checking using IOKit directly
        let powerSourceInfo = IOPSCopyPowerSourcesInfo()?.takeRetainedValue()
        guard let powerSources = IOPSCopyPowerSourcesList(powerSourceInfo)?.takeRetainedValue() as? [CFTypeRef] else {
            return
        }
        
        var newIsCharging = false
        for powerSource in powerSources {
            if let powerSourceDict = IOPSGetPowerSourceDescription(powerSourceInfo, powerSource)?.takeUnretainedValue() as? [String: Any] {
                if let powerSourceState = powerSourceDict[kIOPSPowerSourceStateKey] as? String,
                   powerSourceState == kIOPSACPowerValue {
                    newIsCharging = true
                    break
                }
            }
        }
        
        // Check for charging state change
        if newIsCharging != lastChargingState {
            if newIsCharging && isWaveAnimationActive {
                startChargingEffect()
            } else {
                // Set flag to stop looping after current animation completes
                shouldStopChargingLoop = true
            }
        }
        
        lastChargingState = newIsCharging
        isCharging = newIsCharging
    }
    
    private func startChargingEffect() {
        // Stop any existing timer and reset the stop flag
        chargingEffectTimer?.invalidate()
        chargingEffectProgress = 0
        shouldStopChargingLoop = false
        chargingGlowIntensity = 0
        chargingPulsePhase = 0
        
        // Randomly select an easing type for this animation cycle
        currentEasingType = ChargingEasingType.allCases.randomElement() ?? .linear
        
        let startTime = CACurrentMediaTime()
        chargingEffectTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            let elapsed = CACurrentMediaTime() - startTime
            
            if elapsed < 2.0 {
                // Blue wave runs from left to right in 2 seconds with random easing
                let linearProgress = CGFloat(elapsed / 2.0) // 0 -> 1
                self.chargingEffectProgress = self.applyEasing(linearProgress, type: self.currentEasingType)
                
                // Update visual effects
                self.chargingGlowIntensity = 0.8 + 0.2 * sin(CGFloat(elapsed) * 8) // Pulsing glow
                self.chargingPulsePhase = CGFloat(elapsed * 4) // Pulse phase for throbbing effect
                
            } else if elapsed < 3.0 {
                // 1-second pause after animation completes
                self.chargingEffectProgress = 0
                self.chargingGlowIntensity = 0
            } else {
                // Check if we should continue looping or stop
                if !self.shouldStopChargingLoop && self.isWaveAnimationActive {
                    // Continue the animation loop only if wave animation is still active
                    timer.invalidate()
                    self.startChargingEffect()
                } else {
                    // Stop the animation gracefully after completing the cycle
                    self.chargingEffectProgress = 0
                    timer.invalidate()
                    self.chargingEffectTimer = nil
                    self.shouldStopChargingLoop = false
                }
                return
            }
            
            self.delegate?.batteryChargingEffectDidUpdate()
        }
    }
    
    private func stopChargingEffect() {
        chargingEffectTimer?.invalidate()
        chargingEffectTimer = nil
        chargingEffectProgress = 0
        chargingGlowIntensity = 0
        shouldStopChargingLoop = false
        delegate?.batteryChargingEffectDidUpdate()
    }
    
    // MARK: - Wave Animation State Control
    func setWaveAnimationActive(_ active: Bool) {
        isWaveAnimationActive = active
        
        if !active {
            // When wave animation becomes inactive, stop charging effects gracefully
            shouldStopChargingLoop = true
        } else if active && isCharging {
            // When wave animation becomes active again and we're charging, restart charging effects
            shouldStopChargingLoop = false
            if chargingEffectTimer == nil {
                startChargingEffect()
            }
        }
    }
    
    // MARK: - Easing Functions
    private func applyEasing(_ t: CGFloat, type: ChargingEasingType) -> CGFloat {
        switch type {
        case .linear:
            return t
        case .easeIn:
            return t * t * t
        case .easeOut:
            let invT = 1 - t
            return 1 - (invT * invT * invT)
        case .easeInOut:
            if t < 0.5 {
                return 4 * t * t * t
            } else {
                let f = 2 * t - 2
                return 1 + f * f * f / 2
            }
        case .easeInBack:
            let c1: CGFloat = 1.70158
            let c3 = c1 + 1
            return c3 * t * t * t - c1 * t * t
        case .easeOutBack:
            let c1: CGFloat = 1.70158
            let c3 = c1 + 1
            let invT = t - 1
            return 1 + c3 * pow(invT, 3) + c1 * pow(invT, 2)
        }
    }
    
    func cleanup() {
        batteryMonitorTimer?.invalidate()
        chargingEffectTimer?.invalidate()
        batteryMonitorTimer = nil
        chargingEffectTimer = nil
    }
}

protocol BatteryMonitorDelegate: AnyObject {
    func batteryChargingEffectDidUpdate()
}
