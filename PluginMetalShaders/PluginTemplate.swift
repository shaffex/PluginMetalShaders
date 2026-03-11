//
//  PluginTemplate.swift
//  PluginTemplate
//
//  Created by Peter Popovec on 01/03/2026.
//

import MagicUiFramework
import SwiftUI

struct PluginTemplate: MagicUiPlugin {
    static func initialise() {
        // new views
        MagicUiView.installViewPlugin(name: "template", plugin: TemplatePluginView.self)
        
        // new modifiers
        MagicUiView.installModifierPlugin(name: "colorEffect", plugin: Modifier_colorEffect.self)
        MagicUiView.installModifierPlugin(name: "layerEffect", plugin: Modifier_layerEffect.self)
        MagicUiView.installModifierPlugin(name: "distortionEffect", plugin: Modifier_distortionEffect.self)
        
        // new actions
        MagicUiView.installActionPlugin(name: "printLog", plugin: TemplatePluginAction.self)
    }
}
