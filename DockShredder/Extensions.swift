//
//  Extensions.swift
//  DockShredder
//
//  Created by Pierre Hennequart on 13/10/2015.
//  Copyright © 2015 Janalis. All rights reserved.
//

import Foundation

extension String
{
    var localized: String
    {
        NSLocalizedString(self, tableName: nil, bundle: .main, value: "", comment: "")
    }
}