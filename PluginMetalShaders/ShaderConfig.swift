//
//  ShaderConfig.swift
//  PluginMetalShaders
//
//  Created by Peter Popovec on 11/03/2026.
//

import Foundation
import SwiftUI

/*
 
 Input string example:
 
 shaderFunc:emboss;shaderArgs:[float:0.5;float4:0.1,0.2,0.3,0.4]
 
 */

struct ShaderConfig {
    let function: String
    let args: [String]

    /// FPS extracted from a `fps:<value>` arg, or 0 if not present.
    var fps: Double {
        for arg in args {
            let kv = arg.split(separator: ":", maxSplits: 1).map(String.init)
            if kv[0].trimmingCharacters(in: .whitespaces) == "fps" {
                return Double(kv.count > 1 ? kv[1].trimmingCharacters(in: .whitespaces) : "") ?? 0
            }
        }
        return 0
    }

    func makeShaderArguments() -> [Shader.Argument] {
        args.compactMap { arg in
            // Each arg is "type:value" e.g. "float:0.5" or "float4:0.1,0.2,0.3,0.4"
            let kv = arg.split(separator: ":", maxSplits: 1).map(String.init)
            let type = kv[0].trimmingCharacters(in: .whitespaces)
            let valueStr = kv.count > 1 ? kv[1].trimmingCharacters(in: .whitespaces) : ""
            let components = valueStr.split(separator: ",").compactMap { Float($0.trimmingCharacters(in: .whitespaces)) }

            func f(_ index: Int, default d: Float = 1.0) -> Float { components.count > index ? components[index] : d }

            switch type {
            case "fps":
                return nil  // meta-parameter, not a shader argument
            case "float":
                return .float(f(0))
            case "float2":
                return .float2(f(0), f(1))
            case "float3":
                return .float3(f(0), f(1), f(2))
            case "float4":
                return .float4(f(0), f(1), f(2), f(3))
            case "color":
                return .color(Color(red: Double(f(0)), green: Double(f(1)), blue: Double(f(2)), opacity: Double(f(3, default: 1.0))))
            case "boundingRect":
                return .boundingRect
            default:
                return nil
            }
        }
    }
}

extension String {
    
    func parseShader() -> ShaderConfig? {
        // Split by ";" only at the top level (not inside brackets)
        var topLevelParts = [String]()
        var depth = 0
        var current = ""
        for char in self {
            switch char {
            case "[": depth += 1; current.append(char)
            case "]": depth -= 1; current.append(char)
            case ";" where depth == 0:
                let trimmed = current.trimmingCharacters(in: .whitespaces)
                if !trimmed.isEmpty { topLevelParts.append(trimmed) }
                current = ""
            default:
                current.append(char)
            }
        }
        let lastTrimmed = current.trimmingCharacters(in: .whitespaces)
        if !lastTrimmed.isEmpty { topLevelParts.append(lastTrimmed) }

        // Parse each "key:value" pair
        var parts = [String: String]()
        for part in topLevelParts {
            let kv = part.split(separator: ":", maxSplits: 1).map(String.init)
            guard kv.count == 2 else { continue }
            parts[kv[0].trimmingCharacters(in: .whitespaces)] = kv[1].trimmingCharacters(in: .whitespaces)
        }

        guard let function = parts["shaderFunc"] else { return nil }

        let args = parts["shaderArgs"]?
            .trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
            .split(separator: ";")
            .map { $0.trimmingCharacters(in: .whitespaces) } ?? []

        return ShaderConfig(function: function, args: args)
    }
}
