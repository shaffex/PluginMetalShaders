//
//  NewModifiers.swift
//  PluginTemplate
//
//  Created by Peter Popovec on 01/03/2026.
//

import MagicUiFramework
import SwiftUI

extension View {
//    func shaderEffect(_ effectName: String, isEnabled: Bool = true) -> some View {
//            modifier(ShaderEffectModifier(effectName: effectName, isEnabled: isEnabled))
//        }
//    
//    func posterizeShader(isEnabled: Bool = true) -> some View {
//            shaderEffect("posterize", isEnabled: isEnabled)
//        }
}

struct Modifier_colorEffect: SxModifierProtocol {
    @DynamicNode var node: MagicNode
    
    var shaderFunc: String {
        if let shader = node.modifierValue.parseShader() {
            return shader.function
        }
        return "errorShaderFunc"
    }
    
    var arguments: [Shader.Argument] {
        if let shader = node.modifierValue.parseShader() {
            //print(shader.function) // emboss
            //print(shader.args)     // ["float"]
            return shader.makeShaderArguments()
        }
        
        return []
    }
    
    func body(content: Content) -> some View {
        content.colorEffect(Shader(function: .init(library: .default, name: shaderFunc), arguments: arguments))
    }
}


struct Modifier_layerEffect: SxModifierProtocol {
    @DynamicNode var node: MagicNode
    
    var shaderFunc: String {
        if let shader = node.modifierValue.parseShader() {
            return shader.function
        }
        return "errorShaderFunc"
    }
    
    var arguments: [Shader.Argument] {
        if let shader = node.modifierValue.parseShader() {
            //print(shader.function) // emboss
            //print(shader.args)     // ["float"]
            return shader.makeShaderArguments()
        }
        
        return []
    }
    
    func body(content: Content) -> some View {
        content.layerEffect(Shader(function: .init(library: .default, name: shaderFunc), arguments: arguments), maxSampleOffset: CGSize(width: 0, height: 0))
    }
}

struct Modifier_distortionEffect: SxModifierProtocol {
    @DynamicNode var node: MagicNode
    
    let maxSampleOffset = CGSize(width: 10, height: 10)
    private let startDate = Date()
    
    var shaderFunc: String {
        if let shader = node.modifierValue.parseShader() {
            return shader.function
        }
        return "errorShaderFunc"
    }
    
    var arguments: [Shader.Argument] {
        if let shader = node.modifierValue.parseShader() {
            //print(shader.function)
            //print(shader.args)
            return shader.makeShaderArguments()
        }
        
        return []
    }
    
    func argumentsPlusTime(_ time: Float) -> [Shader.Argument] {
        arguments + [.float(time)]
    }
    
    func body(content: Content) -> some View {
        let fps = node.modifierValue.parseShader()?.fps ?? 0
        if fps > 0 {
            TimelineView(.animation(minimumInterval: 1.0 / fps)) { timeline in
                let time = Float(timeline.date.timeIntervalSince(startDate))
                content.distortionEffect(Shader(function: .init(library: .default, name: shaderFunc), arguments: argumentsPlusTime(time)), maxSampleOffset: maxSampleOffset)
                    .clipped()
            }
            .frame(maxHeight: .infinity)
        } else {
            content.distortionEffect(Shader(function: .init(library: .default, name: shaderFunc), arguments: arguments), maxSampleOffset: maxSampleOffset)
                .clipped()
        }
    }
}
