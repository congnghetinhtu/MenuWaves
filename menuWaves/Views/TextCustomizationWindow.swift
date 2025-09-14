//
//  TextCustomizationWindow.swift
//  menuWaves
//
//  Created by GitHub Copilot on 9/14/25.
//

import SwiftUI
import AppKit

// MARK: - Glass Visual Effect View
struct VisualEffectView: NSViewRepresentable {
    let effect: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode
    
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = effect
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }
    
    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = effect
        nsView.blendingMode = blendingMode
    }
}

// MARK: - Glass Button Style
struct GlassButtonStyle: ButtonStyle {
    enum Variant {
        case primary, secondary, tertiary
    }
    
    let variant: Variant
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(backgroundForVariant)
            .foregroundStyle(foregroundForVariant)
            .font(.system(size: 14, weight: .medium))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(strokeForVariant, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
            .shadow(color: shadowForVariant, radius: 8, x: 0, y: 2)
    }
    
    private var backgroundForVariant: some View {
        switch variant {
        case .primary:
            return AnyView(
                LinearGradient(
                    colors: [.blue.opacity(0.8), .blue.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .background(Material.thin)
            )
        case .secondary:
            return AnyView(RoundedRectangle(cornerRadius: 12).fill(Material.thin))
        case .tertiary:
            return AnyView(RoundedRectangle(cornerRadius: 12).fill(Material.regular))
        }
    }
    
    private var foregroundForVariant: Color {
        switch variant {
        case .primary: return .white
        case .secondary: return .primary
        case .tertiary: return .secondary
        }
    }
    
    private var strokeForVariant: Color {
        switch variant {
        case .primary: return .white.opacity(0.3)
        case .secondary: return .white.opacity(0.2)
        case .tertiary: return .white.opacity(0.15)
        }
    }
    
    private var shadowForVariant: Color {
        switch variant {
        case .primary: return .blue.opacity(0.3)
        case .secondary: return .black.opacity(0.1)
        case .tertiary: return .black.opacity(0.05)
        }
    }
}

// MARK: - Glass Text Field Style
struct GlassTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Material.thin, in: RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct TextCustomizationWindow: View {
    @State private var firstText: String
    @State private var secondText: String
    @State private var previewAnimator: AllyAnimator
    @State private var previewTimer: Timer?
    
    let onApply: (String, String) -> Void
    let onCancel: () -> Void
    
    init(currentFirstText: String, currentSecondText: String, onApply: @escaping (String, String) -> Void, onCancel: @escaping () -> Void) {
        self._firstText = State(initialValue: currentFirstText)
        self._secondText = State(initialValue: currentSecondText)
        self._previewAnimator = State(initialValue: AllyAnimator())
        self.onApply = onApply
        self.onCancel = onCancel
    }
    
    var body: some View {
        ZStack {
            // Liquid glass background
            VisualEffectView(effect: NSVisualEffectView.Material.hudWindow, blendingMode: .behindWindow)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                // Title with glass effect
                HStack {
                    Text("Customize Menu Bar Text")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.primary)
                    Spacer()
                }
                .padding(.top, 8)
                
                // Input fields with glass styling
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("First Text:")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        TextField("Enter first text", text: $firstText)
                            .textFieldStyle(GlassTextFieldStyle())
                            .onChange(of: firstText) { oldValue, newValue in
                                updatePreview()
                            }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Second Text (with gradient animation):")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        TextField("Enter second text", text: $secondText)
                            .textFieldStyle(GlassTextFieldStyle())
                            .onChange(of: secondText) { oldValue, newValue in
                                updatePreview()
                            }
                    }
                }
                
                // Preview section with enhanced glass effect
                VStack(alignment: .leading, spacing: 12) {
                    Text("Preview:")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                    
                    // Glass preview container
                    ZStack {
                        // Background blur effect
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Material.thin)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.white.opacity(0.2), lineWidth: 1)
                            )
                        
                        // Dark preview area to simulate menu bar
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.85))
                            .padding(6)
                        
                        PreviewCanvasView(animator: previewAnimator)
                            .padding(6)
                    }
                    .frame(height: 64)
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 4)
                }
                
                Spacer(minLength: 16)
                
                // Action buttons with glass styling
                HStack(spacing: 16) {
                    Button("Cancel") {
                        stopPreview()
                        onCancel()
                    }
                    .buttonStyle(GlassButtonStyle(variant: .secondary))
                    .keyboardShortcut(.cancelAction)
                    
                    Spacer()
                    
                    Button("Reset to Default") {
                        firstText = "Thanh Solar"
                        secondText = "NEXT"
                        updatePreview()
                    }
                    .buttonStyle(GlassButtonStyle(variant: .tertiary))
                    
                    Button("Apply") {
                        stopPreview()
                        onApply(firstText, secondText)
                    }
                    .buttonStyle(GlassButtonStyle(variant: .primary))
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding(24)
        }
        .frame(width: 600, height: 480)
        .onAppear {
            startPreview()
        }
        .onDisappear {
            stopPreview()
        }
    }
    
    private func updatePreview() {
        previewAnimator.updateCustomText(firstText: firstText, secondText: secondText)
        
        // Ensure the preview stays in the correct state (visible text, no countdown)
        previewAnimator.setPreviewMode()
    }
    
    private func startPreview() {
        previewAnimator.updateCustomText(firstText: firstText, secondText: secondText)
        
        // Set animator to show only the custom text without fade-in/out or countdown
        previewAnimator.setPreviewMode()
        
        let startTime = CACurrentMediaTime()
        
        // Continuous gradient animation timer
        previewTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { _ in
            let elapsed = CACurrentMediaTime() - startTime
            let progress = CGFloat(fmod(elapsed * 0.25, 1.0))
            previewAnimator.updateGradientForPreview(progress)
            
            // Trigger update callback to refresh the preview
            previewAnimator.onUpdate?()
        }
    }
    
    private func stopPreview() {
        previewAnimator.reset()
        previewTimer?.invalidate()
        previewTimer = nil
    }
}

// Custom NSView wrapper for the preview canvas
struct PreviewCanvasView: NSViewRepresentable {
    let animator: AllyAnimator
    
    func makeNSView(context: Context) -> PreviewCanvas {
        let canvas = PreviewCanvas()
        canvas.animator = animator
        animator.onUpdate = {
            DispatchQueue.main.async {
                canvas.needsDisplay = true
            }
        }
        return canvas
    }
    
    func updateNSView(_ nsView: PreviewCanvas, context: Context) {
        nsView.animator = animator
    }
}

// Custom NSView for drawing the preview
class PreviewCanvas: NSView {
    var animator: AllyAnimator?
    
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        
        guard let context = NSGraphicsContext.current?.cgContext,
              let animator = animator else { return }
        
        // Clear background
        context.setFillColor(NSColor.clear.cgColor)
        context.fill(bounds)
        
        // Draw the text with animation
        DrawingHelpers.drawAllyText(in: bounds, allyAnimator: animator, phase: 0)
    }
    
    override var isFlipped: Bool {
        return false
    }
}

// Window controller for managing the text customization window
class TextCustomizationWindowController: NSWindowController {
    convenience init(currentFirstText: String, currentSecondText: String, onApply: @escaping (String, String) -> Void, onCancel: @escaping () -> Void) {
        let contentView = TextCustomizationWindow(
            currentFirstText: currentFirstText,
            currentSecondText: currentSecondText,
            onApply: onApply,
            onCancel: onCancel
        )
        
        let hostingController = NSHostingController(rootView: contentView)
        let window = NSWindow(contentViewController: hostingController)
        
        // Liquid glass window configuration
        window.title = "Customize Text"
        window.setContentSize(NSSize(width: 600, height: 480))
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = true
        window.level = .floating
        window.center()
        window.isReleasedWhenClosed = false
        
        // Enable vibrant background
        if let contentView = window.contentView {
            contentView.wantsLayer = true
            contentView.layer?.backgroundColor = .clear
        }
        
        self.init(window: window)
    }
    
    override func showWindow(_ sender: Any?) {
        super.showWindow(sender)
        window?.makeKeyAndOrderFront(sender)
        NSApp.activate(ignoringOtherApps: true)
        
        // Add entrance animation
        window?.alphaValue = 0
        
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.3
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            window?.animator().alphaValue = 1
        }
    }
}