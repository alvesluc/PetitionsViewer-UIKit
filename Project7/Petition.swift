//
//  Petition.swift
//  Project7
//
//  Created by Macedo on 22/02/26.
//

import Foundation

struct Petition: Codable, Hashable {
    var title: String
    var body: String
    var signatureCount: Int
}
