//
//  MenuBarManager.swift
//  menuWaves
//
//  Created by Van Thanh Pham on 9/1/25.
//

import Foundation
import AppKit

class MenuBarManager {
    var statusItem: NSStatusItem?
    var isDockHidden: Bool = false
    var textCustomizationWindow: TextCustomizationWindowController?
    
    // Custom text properties
    var customFirstText: String = "Thanh Solar"
    var customSecondText: String = "NEXT"
    
    weak var delegate: MenuBarManagerDelegate?
    
    func setupMenuBar(width: CGFloat) {
        statusItem = NSStatusBar.system.statusItem(withLength: width)
        
        // Add right-click menu with text customization and other options
        let menu = NSMenu()
        
        // Text customization section
        let customizeTextItem = NSMenuItem(title: "Customize Text...", action: #selector(showTextCustomizationWindow), keyEquivalent: "t")
        customizeTextItem.target = self
        menu.addItem(customizeTextItem)
        
        let resetTextsItem = NSMenuItem(title: "Reset to Default Texts", action: #selector(resetToDefaultTexts), keyEquivalent: "r")
        resetTextsItem.target = self
        menu.addItem(resetTextsItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let dockItem = NSMenuItem(title: "Hide from Dock", action: #selector(toggleDockVisibility(_:)), keyEquivalent: "h")
        dockItem.target = self
        dockItem.state = isDockHidden ? .on : .off
        menu.addItem(dockItem)
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)
        
        statusItem?.menu = menu
    }
    
    func updateIcon(_ image: NSImage) {
        statusItem?.button?.image = image
    }
    
    @objc func toggleDockVisibility(_ sender: NSMenuItem) {
        isDockHidden.toggle()
        sender.state = isDockHidden ? .on : .off
        if isDockHidden {
            NSApp.setActivationPolicy(.accessory)
        } else {
            NSApp.setActivationPolicy(.regular)
        }
    }
    
    @objc func quitApp() {
        delegate?.menuBarManagerDidRequestQuit()
    }
    
    @objc private func showTextCustomizationWindow() {
        // Close existing window if open
        textCustomizationWindow?.close()
        
        textCustomizationWindow = TextCustomizationWindowController(
            currentFirstText: customFirstText,
            currentSecondText: customSecondText,
            onApply: { [weak self] firstText, secondText in
                self?.customFirstText = firstText
                self?.customSecondText = secondText
                self?.delegate?.menuBarManagerDidUpdateCustomText()
                self?.textCustomizationWindow?.close()
                self?.textCustomizationWindow = nil
            },
            onCancel: { [weak self] in
                self?.textCustomizationWindow?.close()
                self?.textCustomizationWindow = nil
            }
        )
        
        textCustomizationWindow?.showWindow(nil)
    }
    
    @objc private func resetToDefaultTexts() {
        customFirstText = "Thanh Solar"
        customSecondText = "NEXT"
        delegate?.menuBarManagerDidUpdateCustomText()
    }
}

protocol MenuBarManagerDelegate: AnyObject {
    func menuBarManagerDidRequestQuit()
    func menuBarManagerDidUpdateCustomText()
}
