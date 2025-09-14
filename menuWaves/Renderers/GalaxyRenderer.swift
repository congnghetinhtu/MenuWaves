//
//  GalaxyRenderer.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

class GalaxyRenderer {
    // Galaxy properties - optimized for memory usage
    private let sparkleCount = 3
    private let starCount = 13
    private var starPositions: [CGPoint] = []
    private var starAlphas: [CGFloat] = []
    
    // Floating particles - reduced count for better performance
    private let particleCount = 6 // Reduced from 8
    private var particlePositions: [CGPoint] = []
    private var particleVelocities: [CGPoint] = []
    private var particleAlphas: [CGFloat] = []
    
    // Ripple effect - with optimized memory management
    private var ripples: [(position: CGPoint, radius: CGFloat, alpha: CGFloat)] = []
    private var lastRippleTime: TimeInterval = 0
    
    // Computed properties for external access
    var starPositions_public: [CGPoint] { starPositions }
    var starAlphas_public: [CGFloat] { starAlphas }
    var particlePositions_public: [CGPoint] { particlePositions }
    var particleVelocities_public: [CGPoint] { particleVelocities }
    var particleAlphas_public: [CGFloat] { particleAlphas }
    var ripples_public: [(position: CGPoint, radius: CGFloat, alpha: CGFloat)] { ripples }
    
    // Public accessors for counts
    var starCount_public: Int { starCount }
    var particleCount_public: Int { particleCount }
    
    func initialize(size: NSSize) {
        // Pre-allocate arrays for better memory management
        starPositions.reserveCapacity(starCount)
        starAlphas.reserveCapacity(starCount)
        particlePositions.reserveCapacity(particleCount)
        particleVelocities.reserveCapacity(particleCount)
        particleAlphas.reserveCapacity(particleCount)
        
        // Initialize positions and alpha for stars
        starPositions = (0..<starCount).map { i in
            let x = CGFloat(i) / CGFloat(starCount) * size.width + CGFloat.random(in: -8...8)
            let y = CGFloat.random(in: 4...size.height-4)
            return CGPoint(x: x, y: y)
        }
        starAlphas = (0..<starCount).map { _ in CGFloat.random(in: 0.5...1.0) }
        
        // Initialize floating particles
        particlePositions = (0..<particleCount).map { _ in
            CGPoint(x: CGFloat.random(in: 0...size.width), y: CGFloat.random(in: 0...size.height))
        }
        particleVelocities = (0..<particleCount).map { _ in
            CGPoint(x: CGFloat.random(in: -0.5...0.5), y: CGFloat.random(in: -0.3...0.3))
        }
        particleAlphas = (0..<particleCount).map { _ in CGFloat.random(in: 0.3...0.8) }
        
        // Initialize ripples array with reasonable capacity
        ripples.reserveCapacity(3)
    }
    
    func updateParticles(size: NSSize) {
        // Update floating particles with bounds checking
        for i in 0..<particleCount {
            particlePositions[i].x += particleVelocities[i].x
            particlePositions[i].y += particleVelocities[i].y
            
            // Bounce off boundaries
            if particlePositions[i].x < 0 || particlePositions[i].x > size.width {
                particleVelocities[i].x *= -1
                particlePositions[i].x = max(0, min(size.width, particlePositions[i].x))
            }
            if particlePositions[i].y < 0 || particlePositions[i].y > size.height {
                particleVelocities[i].y *= -1
                particlePositions[i].y = max(0, min(size.height, particlePositions[i].y))
            }
            
            // Slightly change alpha - accessing star alphas safely
            let starIndex = i % starCount
            starAlphas[starIndex] += CGFloat.random(in: -0.02...0.02)
            starAlphas[starIndex] = max(0.3, min(1.0, starAlphas[starIndex]))
        }
        
        // Update ripples with more efficient filtering
        ripples.removeAll { ripple in
            ripple.alpha <= 0
        }
        
        // Update remaining ripples in-place
        for i in 0..<ripples.count {
            ripples[i].radius += 2.0
            ripples[i].alpha -= 0.02
        }
        
        // Create new random ripple with limit check
        let now = CACurrentMediaTime()
        if now - lastRippleTime > Double.random(in: 1.0...3.0) && ripples.count < 3 {
            let newRipple = (
                position: CGPoint(x: CGFloat.random(in: 0...size.width), y: CGFloat.random(in: 0...size.height)),
                radius: CGFloat(0),
                alpha: CGFloat(0.3)
            )
            ripples.append(newRipple)
            lastRippleTime = now
        }
    }
}
