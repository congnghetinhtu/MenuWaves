//
//  AllyAnimator.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

class AllyAnimator {
    // MARK: - Constants
    private enum AnimationTiming {
        static let fadeInDuration: TimeInterval = 2.5
        static let holdDuration: TimeInterval = 3.0
        static let flipDuration: TimeInterval = 1.0
        static let countdownDuration: TimeInterval = 6.0
        static let fadeOutDuration: TimeInterval = 1.5
        static let gradientSpeed: CGFloat = 0.25
    }
    
    // MARK: - Properties
    // Ally text animation properties
    private(set) var allyDrawProgress: CGFloat = 0 // 0 -> 2 (0-1: fade-in, 1-2: fade-out)
    
    // Custom text properties
    private(set) var firstText: String = "Thanh Solar"
    private(set) var secondText: String = "NEXT"
    
    // Flip animation properties
    private(set) var isFlipping: Bool = false
    private(set) var flipProgress: CGFloat = 0 // 0 -> 1 (flip animation progress)
    private(set) var showCountdown: Bool = false
    
    // Gradient animation properties for "NEXT"
    private var nextGradientStartTime: TimeInterval = 0
    private(set) var nextGradientProgress: CGFloat = 0 // 0 -> 1 (gradient animation progress)
    private(set) var isNextGradientActive: Bool = false
    
    // Timer
    private var allyFrameTimer: Timer?
    
    // Callback to notify updates
    var onUpdate: (() -> Void)?
    
    // MARK: - Public Methods
    func startAllyAnimation() {
        let startTime = CACurrentMediaTime()
        allyDrawProgress = 0
        
        allyFrameTimer?.invalidate()
        allyFrameTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] timer in
            guard let self = self else { 
                timer.invalidate()
                return 
            }
            
            let elapsed = CACurrentMediaTime() - startTime
            self.updateAnimation(elapsed: elapsed, startTime: startTime, timer: timer)
        }
    }
    
    func updateCustomText(firstText: String, secondText: String) {
        self.firstText = firstText
        self.secondText = secondText
    }
    
    func reset() {
        allyFrameTimer?.invalidate()
        allyFrameTimer = nil
        allyDrawProgress = 0
        isFlipping = false
        showCountdown = false
        flipProgress = 0
        isNextGradientActive = false
        nextGradientProgress = 0
    }
    
    func getCountdownText() -> String {
        let now = Date()
        let calendar = Calendar.current
        let targetDate = calendar.date(from: DateComponents(year: 2050, month: 1, day: 1)) ?? Date()
        let timeRemaining = targetDate.timeIntervalSince(now)
        
        guard timeRemaining > 0 else {
            return "Happy 2050!"
        }
        
        let days = Int(timeRemaining) / (24 * 3600)
        let hours = (Int(timeRemaining) % (24 * 3600)) / 3600
        let minutes = (Int(timeRemaining) % 3600) / 60
        let seconds = Int(timeRemaining) % 60
        
        return String(format: "%dd" + " " + " " + " " + "%02d:%02d:%02d", days, hours, minutes, seconds)
    }
    
    // MARK: - Preview Control Methods
    /// Sets the animator to preview mode for text customization
    func setPreviewMode(drawProgress: CGFloat = 1.0, showCountdown: Bool = false, isFlipping: Bool = false, flipProgress: CGFloat = 0, isGradientActive: Bool = true) {
        allyDrawProgress = drawProgress
        self.showCountdown = showCountdown
        self.isFlipping = isFlipping
        self.flipProgress = flipProgress
        isNextGradientActive = isGradientActive
        if isGradientActive {
            nextGradientStartTime = CACurrentMediaTime()
        }
    }
    
    /// Updates the gradient progress for preview mode
    func updateGradientForPreview(_ progress: CGFloat) {
        nextGradientProgress = progress
    }
    
    // MARK: - Private Methods
    private func updateAnimation(elapsed: TimeInterval, startTime: TimeInterval, timer: Timer) {
        let fadeInEnd = AnimationTiming.fadeInDuration
        let holdEnd = fadeInEnd + AnimationTiming.holdDuration
        let flipEnd = holdEnd + AnimationTiming.flipDuration
        let countdownEnd = flipEnd + AnimationTiming.countdownDuration
        let fadeOutEnd = countdownEnd + AnimationTiming.fadeOutDuration
        
        switch elapsed {
        case 0..<fadeInEnd:
            handleFadeInPhase(elapsed: elapsed, startTime: startTime)
        case fadeInEnd..<holdEnd:
            handleHoldPhase(elapsed: elapsed, startTime: startTime)
        case holdEnd..<flipEnd:
            handleFlipPhase(elapsed: elapsed - holdEnd)
        case flipEnd..<countdownEnd:
            handleCountdownPhase()
        case countdownEnd..<fadeOutEnd:
            handleFadeOutPhase(elapsed: elapsed - countdownEnd)
        default:
            handleAnimationComplete(timer: timer)
        }
        
        // Trigger update callback
        onUpdate?()
    }
    
    private func handleFadeInPhase(elapsed: TimeInterval, startTime: TimeInterval) {
        allyDrawProgress = CGFloat(elapsed / AnimationTiming.fadeInDuration) // 0 -> 1 (fade-in)
        
        // Activate gradient effect from the beginning for seamless transition
        if !isNextGradientActive {
            isNextGradientActive = true
            nextGradientStartTime = startTime
        }
        
        updateGradientProgress(startTime: nextGradientStartTime)
    }
    
    private func handleHoldPhase(elapsed: TimeInterval, startTime: TimeInterval) {
        allyDrawProgress = 1.0 // keep custom text longer
        updateGradientProgress(startTime: nextGradientStartTime)
    }
    
    private func handleFlipPhase(elapsed: TimeInterval) {
        if !isFlipping {
            isFlipping = true
            flipProgress = 0
        }
        
        flipProgress = CGFloat(elapsed / AnimationTiming.flipDuration) // flip in 1 second
        
        if flipProgress >= 0.5 && !showCountdown {
            showCountdown = true
        }
        
        // Continue gradient during flip phase for seamless transition
        if isNextGradientActive && !showCountdown {
            updateGradientProgress(startTime: nextGradientStartTime)
        }
    }
    
    private func handleCountdownPhase() {
        flipProgress = 1.0
        showCountdown = true
    }
    
    private func handleFadeOutPhase(elapsed: TimeInterval) {
        allyDrawProgress = 1.0 + CGFloat(elapsed / AnimationTiming.fadeOutDuration) // fade-out
    }
    
    private func handleAnimationComplete(timer: Timer) {
        allyDrawProgress = 2.0
        isFlipping = false
        showCountdown = false
        flipProgress = 0
        isNextGradientActive = false
        nextGradientProgress = 0
        timer.invalidate()
        allyFrameTimer = nil
    }
    
    private func updateGradientProgress(startTime: TimeInterval) {
        if isNextGradientActive {
            let gradientElapsed = CACurrentMediaTime() - startTime
            nextGradientProgress = CGFloat(fmod(gradientElapsed * AnimationTiming.gradientSpeed, 1.0))
        }
    }
}
