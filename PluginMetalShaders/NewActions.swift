//
//  NewActions.swift
//  PluginTemplate
//
//  Created by Peter Popovec on 01/03/2026.
//

import MagicUiFramework

struct TemplatePluginAction: SxActionProtocol {
    var node: MagicNode?
    
    func execute(_ actionString: String) {
        print("Action print executed with param: \(actionString)")
    }
}
