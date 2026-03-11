//
//  ContentView.swift
//  PluginTemplate
//
//  Created by Peter Popovec on 01/03/2026.
//

import SwiftUI
import MagicUiFramework

struct ContentView: View {
    init() {
        PluginTemplate.initialise()
    }
    
    let xml = """
        <body>
            <template color="green" rotateDegrees="20" onTapGesture="printLog:My parameter"/>
        </body>
        """
    
    var body: some View {
        //MagicUiView(string: xml)
        MagicUiView(resource: "Screen")
    }
}

#Preview {
    ContentView()
}
