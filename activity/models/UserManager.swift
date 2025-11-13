//
//  UserManager.swift
//  activity
//
//  Created by Claude Code on 10/11/2025.
//

import Foundation
import Combine

/// Singleton class to manage user data and persist it across the app
class UserManager: ObservableObject {
    static let shared = UserManager()

    @Published var userName: String {
        didSet {
            saveUserName()
        }
    }

    @Published var userFavoriteCategories: [String] {
        didSet {
            saveFavoriteCategories()
        }
    }

    private let userNameKey = "userName"
    private let favoriteCategoriesKey = "userFavoriteCategories"
    private let hasCompletedOnboardingKey = "hasCompletedOnboarding"

    private init() {
        // Load saved data from UserDefaults
        self.userName = UserDefaults.standard.string(forKey: userNameKey) ?? ""
        self.userFavoriteCategories = UserDefaults.standard.array(forKey: favoriteCategoriesKey) as? [String] ?? []
    }

    // MARK: - Save Methods

    private func saveUserName() {
        UserDefaults.standard.set(userName, forKey: userNameKey)
    }

    private func saveFavoriteCategories() {
        UserDefaults.standard.set(userFavoriteCategories, forKey: favoriteCategoriesKey)
    }

    func saveUserData(name: String, categories: [String]) {
        self.userName = name
        self.userFavoriteCategories = categories
        UserDefaults.standard.set(true, forKey: hasCompletedOnboardingKey)
    }

    // MARK: - Check Methods

    var hasCompletedOnboarding: Bool {
        return UserDefaults.standard.bool(forKey: hasCompletedOnboardingKey)
    }

    // MARK: - Get User Interests as String

    /// Returns user interests formatted for AI prompt
    var userInterestsForAI: String {
        if userFavoriteCategories.isEmpty {
            return "لم يحدد المستخدم اهتماماته بعد"
        }
        return userFavoriteCategories.joined(separator: "، ")
    }

    // MARK: - Reset Method (for testing)

    func resetOnboarding() {
        UserDefaults.standard.removeObject(forKey: hasCompletedOnboardingKey)
        UserDefaults.standard.removeObject(forKey: userNameKey)
        UserDefaults.standard.removeObject(forKey: favoriteCategoriesKey)
        userName = ""
        userFavoriteCategories = []
    }
}
