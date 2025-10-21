//
//  View+Extensions.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI

// MARK: - View Extensions
extension View {
    /// Adds a loading overlay to the view
    func loadingOverlay(isLoading: Bool) -> some View {
        self.overlay(
            Group {
                if isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    VStack {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.2)
                        
                        Text("Loading...")
                            .foregroundColor(.white)
                            .font(.caption)
                            .padding(.top, 8)
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(12)
                }
            }
        )
    }
    
    /// Adds error alert functionality
    func errorAlert(errorMessage: String?, isPresented: Binding<Bool>) -> some View {
        self.alert("Error", isPresented: isPresented) {
            Button("OK") {
                isPresented.wrappedValue = false
            }
        } message: {
            Text(errorMessage ?? "An unknown error occurred")
        }
    }
    
    /// Adds haptic feedback to button taps
    func hapticFeedback(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) -> some View {
        self.onTapGesture {
            let impactFeedback = UIImpactFeedbackGenerator(style: style)
            impactFeedback.impactOccurred()
        }
    }
    
    /// Adds keyboard dismissal on tap
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

// MARK: - Color Extensions
extension Color {
    static let primaryBlue = Color(red: 0.0, green: 0.48, blue: 1.0)
    static let primaryGreen = Color(red: 0.0, green: 0.78, blue: 0.33)
    static let primaryRed = Color(red: 1.0, green: 0.23, blue: 0.19)
    static let primaryOrange = Color(red: 1.0, green: 0.58, blue: 0.0)
}

// MARK: - Date Extensions
extension Date {
    func timeAgo() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
