//
//  DrawingHelpers.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

extension NSImage {
    static func createMenuBarIcon(
        size: NSSize,
        waveAnimator: WaveAnimator,
        allyAnimator: AllyAnimator,
        galaxyRenderer: GalaxyRenderer,
        chargingEffectProgress: CGFloat,
        batteryMonitor: BatteryMonitor? = nil
    ) -> NSImage {
        let image = NSImage(size: size)
        image.lockFocus()
        
        // Optimized context setup - only configure when needed
        guard let context = NSGraphicsContext.current?.cgContext else { 
            image.unlockFocus()
            return image 
        }
        
        // Configure graphics context once for better performance
        context.setShouldAntialias(true)
        context.setAllowsAntialiasing(true)
        context.interpolationQuality = .high
        
        let rect = NSRect(origin: .zero, size: size)
        
        // Draw background elements (galaxy, particles, ripples) only when visible
        DrawingHelpers.drawGalaxy(in: rect, galaxyRenderer: galaxyRenderer, phase: waveAnimator.phase)
        DrawingHelpers.drawParticles(in: rect, galaxyRenderer: galaxyRenderer, phase: waveAnimator.phase)
        DrawingHelpers.drawRipples(in: rect, galaxyRenderer: galaxyRenderer, phase: waveAnimator.phase)
        
        if waveAnimator.isWaveActive || waveAnimator.isReversing {
            // Only show charging effects during normal wave animation, not during ally animation
            let chargingProgress = waveAnimator.isWaveActive ? chargingEffectProgress : 0
            let batteryMonitorForCharging = waveAnimator.isWaveActive ? batteryMonitor : nil
            DrawingHelpers.drawWave(in: rect, waveAnimator: waveAnimator, chargingEffectProgress: chargingProgress, batteryMonitor: batteryMonitorForCharging)
        }
        
        // Ally text effect with flip transition
        if waveAnimator.isReversing {
            DrawingHelpers.drawAllyText(in: rect, allyAnimator: allyAnimator, phase: waveAnimator.phase)
        }
        
        image.unlockFocus()
        return image
    }
}

class DrawingHelpers {
    static func drawGalaxy(in rect: NSRect, galaxyRenderer: GalaxyRenderer, phase: CGFloat) {
        // Early exit if no stars to draw
        guard galaxyRenderer.starCount_public > 0 else { return }
        
        // Cache commonly used values
        let starSpeed: CGFloat = 0.35
        let phaseOffset = phase * starSpeed
        
        // Draw background galaxy with twinkling stars - optimized loop
        for i in 0..<galaxyRenderer.starCount_public {
            let base = galaxyRenderer.starPositions_public[i]
            let offset = sin(phaseOffset + CGFloat(i) * 1.3) * 6
            let x = base.x + offset
            let y = base.y
            
            // Skip stars outside visible bounds
            guard x >= -2 && x <= rect.width + 2 && y >= -2 && y <= rect.height + 2 else { continue }
            
            let starSize = 1.2 + CGFloat(i % 3) * 0.5
            let alpha = galaxyRenderer.starAlphas_public[i]
            
            NSColor(calibratedWhite: 1.0, alpha: alpha).setFill()
            let starRect = NSRect(x: x, y: y, width: starSize, height: starSize)
            NSBezierPath(ovalIn: starRect).fill()
        }
    }
    
    static func drawParticles(in rect: NSRect, galaxyRenderer: GalaxyRenderer, phase: CGFloat) {
        // Early exit if no particles to draw
        guard galaxyRenderer.particleCount_public > 0 else { return }
        
        // Optimized particle drawing with reduced blur trails for performance
        let particleBlurTrails = 2 // Reduced from 3
        let trailSpacing: CGFloat = 0.8
        let time = phase * 0.1
        
        // Draw floating particles
        for i in 0..<galaxyRenderer.particleCount_public {
            let position = galaxyRenderer.particlePositions_public[i]
            
            // Skip particles outside visible bounds (with margin for trails)
            guard position.x >= -10 && position.x <= rect.width + 10 && 
                  position.y >= -10 && position.y <= rect.height + 10 else { continue }
            
            let hue = fmod(time + CGFloat(i) * 0.3, 1.0)
            let baseAlpha = galaxyRenderer.particleAlphas_public[i]
            let velocity = galaxyRenderer.particleVelocities_public[i]
            
            // Pre-calculate color to avoid repeated NSColor creation
            let baseColor = NSColor(hue: hue, saturation: 0.7, brightness: 0.9, alpha: baseAlpha * 0.6)
            
            // Draw particle with optimized motion blur trails
            for trail in 0..<particleBlurTrails {
                let trailAlpha = baseAlpha * (1.0 - CGFloat(trail) * 0.5) // Simplified calculation
                let trailOffset = CGFloat(trail) * trailSpacing
                let trailX = position.x - velocity.x * trailOffset * 3
                let trailY = position.y - velocity.y * trailOffset * 3
                
                let color = baseColor.withAlphaComponent(trailAlpha)
                color.setFill()
                
                let size = CGFloat.random(in: 1.5...3.0) * (1.0 - CGFloat(trail) * 0.2)
                let particleRect = NSRect(x: trailX-size/2, y: trailY-size/2, width: size, height: size)
                NSBezierPath(ovalIn: particleRect).fill()
            }
        }
    }
    
    static func drawRipples(in rect: NSRect, galaxyRenderer: GalaxyRenderer, phase: CGFloat) {
        // Early exit if no ripples to draw
        guard !galaxyRenderer.ripples_public.isEmpty else { return }
        
        // Optimized ripple drawing with reduced blur layers
        for ripple in galaxyRenderer.ripples_public {
            // Skip ripples outside visible bounds
            let rippleBounds = NSRect(
                x: ripple.position.x - ripple.radius - 2,
                y: ripple.position.y - ripple.radius - 2,
                width: (ripple.radius + 2) * 2,
                height: (ripple.radius + 2) * 2
            )
            guard rippleBounds.intersects(rect) else { continue }
            
            // Reduced blur layers for better performance
            for blurLayer in 0..<2 {
                let blurAlpha = ripple.alpha * (1.0 - CGFloat(blurLayer) * 0.5)
                guard blurAlpha > 0.01 else { continue } // Skip drawing very transparent layers
                
                let blurRadius = ripple.radius + CGFloat(blurLayer) * 0.8
                
                let color = NSColor(calibratedWhite: 1.0, alpha: blurAlpha * 0.4)
                color.setStroke()
                let ripplePath = NSBezierPath(ovalIn: NSRect(
                    x: ripple.position.x - blurRadius,
                    y: ripple.position.y - blurRadius,
                    width: blurRadius * 2,
                    height: blurRadius * 2
                ))
                ripplePath.lineWidth = 1.0 - CGFloat(blurLayer) * 0.3
                ripplePath.stroke()
            }
        }
    }
    
    static func drawWave(in rect: NSRect, waveAnimator: WaveAnimator, chargingEffectProgress: CGFloat, batteryMonitor: BatteryMonitor? = nil) {
        // Cache commonly used values for better performance
        let amplitude = waveAnimator.amplitude
        let frequency = waveAnimator.frequency
        let midY = rect.midY
        let maxX: CGFloat = waveAnimator.isReversing ? 
            rect.maxX - (rect.width * waveAnimator.drawProgress) : 
            rect.minX + (rect.width * waveAnimator.drawProgress)
        let strideStep: CGFloat = max(1.0, rect.width / 300) // Optimized stride step
        let tailEffect = 0.7 + 0.3 * sin(waveAnimator.phase * 0.25)
        let tailStart = rect.width * 0.7
        var prevPt: NSPoint? = nil
        let lw = max(2, rect.width / 50)
        
        // Reduced motion blur layers for better performance
        let blurLayers = 2 // Reduced from 3
        let motionOffset = 1.2 * sin(waveAnimator.phase * 0.5)
        
        // Pre-calculate time-based values
        let time = waveAnimator.phase * 0.05
        // Pre-calculate gradient colors for better performance
        let glowIntensity = batteryMonitor?.chargingGlowIntensity_public ?? 1.0
        let pulseEffect = 1.0 + 0.3 * sin((batteryMonitor?.chargingPulsePhase_public ?? 0) * 2)
        
        // Cached charging colors for performance
        let chargingColors: [NSColor] = [
            NSColor(calibratedRed: 0.0, green: 1.0 * pulseEffect, blue: 1.0 * pulseEffect, alpha: glowIntensity),
            NSColor(calibratedRed: 0.2, green: 1.0 * pulseEffect, blue: 0.8 * pulseEffect, alpha: glowIntensity),
            NSColor(calibratedRed: 1.0 * pulseEffect, green: 1.0 * pulseEffect, blue: 0.0, alpha: glowIntensity),
            NSColor(calibratedRed: 0.0, green: 0.8 * pulseEffect, blue: 1.0 * pulseEffect, alpha: glowIntensity),
            NSColor(calibratedRed: 0.6 * pulseEffect, green: 1.0 * pulseEffect, blue: 0.6 * pulseEffect, alpha: glowIntensity)
        ]
        
        // Cached original colors for performance
        let originalColors: [NSColor] = [
            NSColor(calibratedRed: 0.45 + 0.2*sin(time), green: 0.62 + 0.1*cos(time*1.3), blue: 1.0, alpha: 1),
            NSColor(calibratedRed: 0.62 + 0.1*cos(time*0.7), green: 0.38, blue: 1.0 - 0.1*sin(time), alpha: 1),
            NSColor(calibratedWhite: 0.85 + 0.1*sin(time*2), alpha: 1),
            NSColor(calibratedWhite: 0.65, alpha: 1),
            NSColor(calibratedRed: 0.30, green: 0.65 + 0.15*sin(time*1.5), blue: 1.0, alpha: 1)
        ]
        
        // Pre-calculate charging effect parameters for better performance
        let hasChargingEffect = chargingEffectProgress > 0
        let waveWidth: CGFloat = 0.7
        let glowWidth: CGFloat = 1.2
        let waveCenter = chargingEffectProgress
        let waveStart = waveCenter - waveWidth/2
        let waveEnd = waveCenter + waveWidth/2
        let glowStart = waveCenter - glowWidth/2
        let glowEnd = waveCenter + glowWidth/2
        
        // Optimized wave drawing loop
        for layer in 0..<blurLayers {
            let layerAlpha = 1.0 - CGFloat(layer) * 0.4 // Increased alpha reduction for fewer layers
            let layerOffset = CGFloat(layer) * motionOffset * 0.5
            
            prevPt = nil
            let xRange: [CGFloat] = waveAnimator.isReversing ? 
                stride(from: rect.maxX, to: maxX, by: -strideStep).map { $0 } : 
                stride(from: rect.minX, to: maxX, by: strideStep).map { $0 }
            
            let rangeCount = CGFloat(xRange.count)
            guard rangeCount > 0 else { continue }
                
            for (i, x) in xRange.enumerated() {
                var amp = amplitude
                if x > tailStart {
                    let tailRatio = (x - tailStart) / (rect.width - tailStart)
                    amp *= (1.0 - tailRatio * tailEffect)
                }
                let y = midY + amp * sin(frequency * (x / rect.width * 2 * .pi) + waveAnimator.phase) + layerOffset
                let pt = NSPoint(x: x, y: y)
                
                if let prev = prevPt {
                    let frac = CGFloat(i) / (rangeCount - 1)
                    let positionRatio = x / rect.width
                    
                    // Optimized charging wave effect calculation
                    let greenIntensity: CGFloat
                    if hasChargingEffect {
                        if positionRatio >= glowStart && positionRatio <= glowEnd {
                            if positionRatio >= waveStart && positionRatio <= waveEnd {
                                // Inner bright core - optimized calculation
                                let localPosition = (positionRatio - waveStart) / waveWidth
                                greenIntensity = localPosition <= 0.5 ? localPosition * 2 : (1.0 - localPosition) * 2
                            } else {
                                // Outer glow effect - optimized calculation
                                let glowPosition = (positionRatio - glowStart) / glowWidth
                                let distanceFromCenter = abs(glowPosition - 0.5) * 2
                                greenIntensity = (1.0 - distanceFromCenter) * 0.4
                            }
                        } else {
                            greenIntensity = 0.0
                        }
                    } else {
                        greenIntensity = 0.0
                    }
                    
                    // Optimized color calculation
                    let colorIdx = Int(frac * CGFloat(originalColors.count-1))
                    let nextIdx = min(colorIdx+1, originalColors.count-1)
                    let localFrac = (frac * CGFloat(originalColors.count-1)) - CGFloat(colorIdx)
                    
                    var originalColor = originalColors[colorIdx].blended(withFraction: localFrac, of: originalColors[nextIdx]) ?? originalColors[colorIdx]
                    
                    // Apply background dimming only when needed
                    if hasChargingEffect && greenIntensity < 0.1 {
                        originalColor = originalColor.withAlphaComponent(originalColor.alphaComponent * 0.3)
                    }
                    
                    let finalColor = greenIntensity > 0 ? 
                        originalColor.blended(withFraction: greenIntensity, of: chargingColors[colorIdx].blended(withFraction: localFrac, of: chargingColors[nextIdx]) ?? chargingColors[colorIdx]) ?? originalColor :
                        originalColor
                    
                    let blurColor = finalColor.withAlphaComponent(layerAlpha)
                    blurColor.setStroke()
                    
                    let seg = NSBezierPath()
                    seg.move(to: prev)
                    seg.line(to: pt)
                    seg.lineCapStyle = .round
                    seg.lineWidth = lw * (layer == 0 ? 1.0 : 0.7)
                    seg.stroke()
                }
                prevPt = pt
            }
        }

        // Optimized sparkle effects - only draw when wave is complete
        if waveAnimator.drawProgress >= 1.0 {
            let sparkleCount = 3
            let sparkleSpacing = 1.0 / CGFloat(sparkleCount + 1)
            let phaseOffset = waveAnimator.phase * 1.5
            
            for i in 0..<sparkleCount {
                let sparkleX = rect.minX + CGFloat(i + 1) * sparkleSpacing * rect.width
                let sparkleY = midY + amplitude * sin(frequency * (sparkleX / rect.width * 2 * .pi) + waveAnimator.phase + CGFloat(i))
                let sparkleSize = 1.2 + CGFloat(i % 3) * 0.5
                let sparkleAlpha = 0.7 + 0.3 * sin(phaseOffset + CGFloat(i) * 2)
                
                NSColor(calibratedWhite: 1.0, alpha: sparkleAlpha).setFill()
                let sparkleRect = NSRect(x: sparkleX-0.5, y: sparkleY-0.5, width: sparkleSize, height: sparkleSize)
                NSBezierPath(ovalIn: sparkleRect).fill()
            }
        }

        // Optimized star drawing
        let starPhaseSpeed: CGFloat = 0.25
        let starX = rect.maxX
        let starY = midY + amplitude * sin(frequency * (starX / rect.width * 2 * .pi) + waveAnimator.phase * starPhaseSpeed)
        let tipOffset: CGFloat = 3
        let starPoint = NSPoint(x: starX, y: starY - tipOffset)
        drawStar(at: starPoint, size: 8)
    }
    
    static func drawAllyText(in rect: NSRect, allyAnimator: AllyAnimator, phase: CGFloat) {
        let displayText = allyAnimator.showCountdown ? allyAnimator.getCountdownText() : "\(allyAnimator.firstText) \(allyAnimator.secondText)"
        let font = NSFont.systemFont(ofSize: allyAnimator.showCountdown ? 11 : 13, weight: .bold)
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        
        // Optimized ease-in-out cubic function
        func easeInOut(_ t: CGFloat) -> CGFloat {
            let t1 = min(max(t, 0), 1)
            return t1 < 0.5 ? 4*t1*t1*t1 : 1 - pow(-2*t1+2, 3)/2
        }
        
        // Pre-calculate animation values
        let fadeIn = min(allyAnimator.allyDrawProgress, 1.0)
        let fadeOut = max(0, min(allyAnimator.allyDrawProgress-1.0, 1.0))
        let alpha: CGFloat = fadeIn < 1.0 ? easeInOut(fadeIn) : 1.0 - easeInOut(fadeOut)
        
        // Early exit if alpha is too low to be visible
        guard alpha > 0.01 else { return }
        
        // Optimized scale bounce effect
        let bounceScale: CGFloat
        if fadeIn < 1.0 {
            bounceScale = 0.6 + 0.4 * easeInOut(fadeIn) + 0.2 * sin(fadeIn * .pi * 3) * (1 - fadeIn)
        } else {
            bounceScale = 1.0 - 0.3 * easeInOut(fadeOut)
        }
        
        // Optimized position calculation
        let centerX: CGFloat = rect.width/2
        let y: CGFloat = 2
        let w: CGFloat = rect.width
        let h: CGFloat = rect.height-4
        let x: CGFloat
        if fadeIn < 1.0 {
            x = centerX * easeInOut(fadeIn) // Simplified from (startX + (centerX-startX)*easeInOut(fadeIn))
        } else {
            x = centerX + (rect.width - centerX) * easeInOut(fadeOut)
        }
        
        // Optimized transform handling
        NSGraphicsContext.saveGraphicsState()
        let transform = NSAffineTransform()
        transform.translateX(by: x, yBy: y + h/2)
        
        // Simplified flip effect
        if allyAnimator.isFlipping {
            let flipScaleY = max(0.1, abs(cos(allyAnimator.flipProgress * .pi)))
            transform.scaleX(by: bounceScale, yBy: bounceScale * flipScaleY)
        } else {
            transform.scaleX(by: bounceScale, yBy: bounceScale)
        }
        
        transform.translateX(by: -x, yBy: -(y + h/2))
        transform.concat()
        
        // Optimized text drawing - removed motion blur for better performance
        let textRect = NSRect(x: x-w/2, y: y, width: w, height: h)
        
        // Optimized text drawing
        if !allyAnimator.showCountdown && displayText == "\(allyAnimator.firstText) \(allyAnimator.secondText)" && allyAnimator.isNextGradientActive {
            // Gradient effect for second text
            drawGradientText(displayText, allyAnimator: allyAnimator, in: textRect, font: font, style: style, alpha: alpha, gradientProgress: allyAnimator.nextGradientProgress)
        } else {
            // Normal text - single layer for better performance
            let textColor = allyAnimator.showCountdown ? 
                NSColor(calibratedRed: 1.0, green: 0.8, blue: 0.2, alpha: alpha) :
                NSColor.white.withAlphaComponent(alpha)
            
            let attrs: [NSAttributedString.Key: Any] = [
                .font: font,
                .foregroundColor: textColor,
                .paragraphStyle: style
            ]
            
            let attrStr = NSAttributedString(string: displayText, attributes: attrs)
            attrStr.draw(in: textRect)
        }
        
        NSGraphicsContext.restoreGraphicsState()
    }
    
    private static func drawGradientText(_ text: String, allyAnimator: AllyAnimator, in rect: NSRect, font: NSFont, style: NSMutableParagraphStyle, alpha: CGFloat, gradientProgress: CGFloat) {
        let baseText = "\(allyAnimator.firstText) "
        let nextText = allyAnimator.secondText
        
        // Draw first text part normally
        let baseColor = NSColor.white.withAlphaComponent(alpha)
        let baseAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: baseColor,
            .paragraphStyle: style
        ]
        
        let baseAttrStr = NSAttributedString(string: baseText, attributes: baseAttrs)
        let baseSize = baseAttrStr.size()
        
        // Calculate actual size for second text
        let nextTextAttrStr = NSAttributedString(string: nextText, attributes: baseAttrs)
        let nextTextSize = nextTextAttrStr.size()
        let textPadding: CGFloat = 4.0 // Padding between first and second text
        let totalActualSize = NSSize(width: baseSize.width + textPadding + nextTextSize.width, height: max(baseSize.height, nextTextSize.height))
        
        // Check if text exceeds available width and adjust font size if needed
        let availableWidth = rect.width * 0.9 // Leave 10% padding
        let adjustedFont: NSFont
        let scaleFactor: CGFloat
        
        if totalActualSize.width > availableWidth {
            scaleFactor = availableWidth / totalActualSize.width
            let newFontSize = max(8.0, font.pointSize * scaleFactor) // Minimum font size of 8
            adjustedFont = NSFont.systemFont(ofSize: newFontSize, weight: .bold)
        } else {
            adjustedFont = font
            scaleFactor = 1.0
        }
        
        // Recalculate sizes with adjusted font
        let adjustedBaseAttrs: [NSAttributedString.Key: Any] = [
            .font: adjustedFont,
            .foregroundColor: baseColor,
            .paragraphStyle: style
        ]
        
        let adjustedBaseAttrStr = NSAttributedString(string: baseText, attributes: adjustedBaseAttrs)
        let adjustedBaseSize = adjustedBaseAttrStr.size()
        let adjustedNextTextAttrStr = NSAttributedString(string: nextText, attributes: adjustedBaseAttrs)
        let adjustedNextTextSize = adjustedNextTextAttrStr.size()
        let adjustedTotalSize = NSSize(width: adjustedBaseSize.width + textPadding + adjustedNextTextSize.width, height: max(adjustedBaseSize.height, adjustedNextTextSize.height))
        
        let baseRect = NSRect(
            x: rect.origin.x + (rect.width - adjustedTotalSize.width) / 2,
            y: rect.origin.y + (rect.height - adjustedBaseSize.height) / 2,
            width: adjustedBaseSize.width,
            height: adjustedBaseSize.height
        )
        adjustedBaseAttrStr.draw(in: baseRect)
        
        // Draw second text with gradient using proper character metrics
        let nextRect = NSRect(
            x: baseRect.maxX + textPadding,
            y: baseRect.origin.y,
            width: adjustedNextTextSize.width,
            height: adjustedBaseSize.height
        )
        
        let nextChars = Array(nextText)
        
        // Calculate individual character widths using font metrics
        let charAttrs: [NSAttributedString.Key: Any] = [.font: adjustedFont]
        let charWidths = nextChars.map { char in
            NSAttributedString(string: String(char), attributes: charAttrs).size().width
        }
        
        let gradientWidth: CGFloat = 0.3 // Reduced for smoother gradient
        var cumulativeWidth: CGFloat = 0
        
        for (i, char) in nextChars.enumerated() {
            let charWidth = charWidths[i]
            let charRect = NSRect(
                x: nextRect.origin.x + cumulativeWidth,
                y: nextRect.origin.y,
                width: charWidth,
                height: nextRect.height
            )
            
            // Use position based on actual character placement
            let charCenterPosition = (cumulativeWidth + charWidth / 2) / adjustedNextTextSize.width
            let wavePosition = gradientProgress * (1.0 + 2.0 * gradientWidth) - gradientWidth
            let distanceFromWave = abs(charCenterPosition - wavePosition)
            
            let charColor: NSColor
            if distanceFromWave < gradientWidth {
                let gradientT = 1.0 - (distanceFromWave / gradientWidth)
                let smoothGradientT = gradientT * gradientT * (3.0 - 2.0 * gradientT)
                
                let hue = fmod(gradientProgress * 1.5 + charCenterPosition * 0.3, 1.0)
                let gradientColor = NSColor(hue: hue, saturation: 0.8, brightness: 1.0, alpha: alpha)
                
                charColor = NSColor(
                    calibratedRed: 1.0 + (gradientColor.redComponent - 1.0) * smoothGradientT,
                    green: 1.0 + (gradientColor.greenComponent - 1.0) * smoothGradientT,
                    blue: 1.0 + (gradientColor.blueComponent - 1.0) * smoothGradientT,
                    alpha: alpha
                )
            } else {
                charColor = NSColor.white.withAlphaComponent(alpha)
            }
            
            let charFinalAttrs: [NSAttributedString.Key: Any] = [
                .font: adjustedFont,
                .foregroundColor: charColor,
                .paragraphStyle: style
            ]
            
            let charAttrStr = NSAttributedString(string: String(char), attributes: charFinalAttrs)
            charAttrStr.draw(in: charRect)
            
            cumulativeWidth += charWidth
        }
    }
    
    private static func drawStar(at point: NSPoint, size: CGFloat) {
        let path = NSBezierPath()
        let starPoints = 5
        let r = size / 2
        let center = point
        let angle = CGFloat.pi / 2
        
        for i in 0...starPoints {
            let theta = angle + CGFloat(i) * 2 * .pi / CGFloat(starPoints)
            let x = center.x + r * cos(theta)
            let y = center.y + r * sin(theta)
            if i == 0 {
                path.move(to: NSPoint(x: x, y: y))
            } else {
                path.line(to: NSPoint(x: x, y: y))
            }
        }
        
        NSColor.systemYellow.setFill()
        path.close()
        path.fill()
        NSColor.systemOrange.setStroke()
        path.lineWidth = 1.2
        path.stroke()
    }
}
