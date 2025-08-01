//
//  UserModel.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//
import UIKit

struct User: Codable {
    var name: String
    var age: Int
    var location: String
    var interests: [String]
}
