//
//  User.swift
//  activity
//
//  Created by Hussein Alsari on 15/05/1447 AH.
//

import Foundation
import Combine
// MARK: - User Model
class User: ObservableObject {
    @Published var name: String
    @Published var favoriteCategories: [String]
    
    init(name: String, favoriteCategories: [String] = []) {
        self.name = name
        self.favoriteCategories = favoriteCategories
    }
    
    // Get user initials for profile display
    var initials: String {
        let words = name.split(separator: " ")
        if words.count >= 2 {
            return String(words[0].prefix(1)) + String(words[1].prefix(1))
        } else {
            return String(name.prefix(1))
        }
    }
    
    // Check if a category is favorited
    func isFavorite(_ category: String) -> Bool {
        return favoriteCategories.contains(category)
    }
    
    // Toggle favorite category
    func toggleFavorite(_ category: String) {
        if let index = favoriteCategories.firstIndex(of: category) {
            favoriteCategories.remove(at: index)
        } else {
            favoriteCategories.append(category)
        }
    }
}
