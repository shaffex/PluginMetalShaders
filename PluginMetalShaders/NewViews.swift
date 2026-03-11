//
//  NewViews.swift
//  PluginTemplate
//
//  Created by Peter Popovec on 01/03/2026.
//

import MagicUiFramework
import SwiftUI

struct TemplatePluginView: SxViewProtocol {
    @DynamicNode var node: MagicNode
    
    var body: some View {
        VStack {
            Text("Template Plugin").font(.largeTitle)
            Text("Test Plugin")
        }
        .padding()
        .background(Color(hex: node.getAttribute("color") ?? "red"))
        .cornerRadius(16)
    }
}

#Preview {
    TemplatePluginView(node: .preview)
}

extension Color {
    private static func getColorFromString(_ string: String) -> Color {
        switch string {
        case "black": return .black
        case "white": return .white
        case "gray": return .gray
        case "red": return .red
        case "green": return .green
        case "blue": return .blue
        case "cyan": return .cyan
        case "yellow": return .yellow
        case "orange": return .orange
        case "purple": return .purple
        case "brown": return .brown
        case "mint": return .mint
        case "teal": return .teal
        case "pink": return .pink
        case "indigo": return .indigo
            
        case "primary": return .primary
        case "secondary": return .secondary
        case "accentColor": return .accentColor
            
#if !os(watchOS) && !os(macOS)
        //case "inversePrimary": return .inversePrimary
        //case "systemBackground": return .systemBackground
        //case "testDynamic": return .testDynamic
#endif
            
        //case "random": return randomColor()
            
        default:
            return .clear // This color will be returned if all attempts fail
        }
    }
    
    init(hex: String) {
        var formattedHex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        
        var alpha: Double = 1.0
        
        if formattedHex.count == 8 {
            let alphaHex = formattedHex.suffix(2)
            formattedHex = String(formattedHex.dropLast(2))
            
            if let alphaValue = Double("0x\(alphaHex)") {
                alpha = alphaValue / 255.0
            }
        }
        
        guard formattedHex.count == 6, let rgbValue = Int(formattedHex, radix: 16) else {
            //self.init(.displayP3, red: 0, green: 0, blue: 0, opacity: 0)
            self.init(UIColor(Color.getColorFromString(hex)))
            return
        }
        
        let red = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let green = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let blue = Double(rgbValue & 0x0000FF) / 255.0
        
        //self.init(.displayP3, red: red, green: green, blue: blue, opacity: alpha)
        self.init(.displayP3, red: red, green: green, blue: blue, opacity: alpha)
    }
}
