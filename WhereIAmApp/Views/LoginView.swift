//
//  LoginView.swift
//  WhereIAmApp
//
//  Created by Aldiyar Aitpayev on 21.10.2025.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    @State private var showingRegister = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Logo or App Title
                VStack {
                    Image(systemName: "location.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.blue)
                    
                    Text("Where I Am")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("Track your location safely")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 50)
                
                Spacer()
                
                if showingRegister {
                    RegisterFormView()
                        .environmentObject(authViewModel)
                } else {
                    LoginFormView()
                        .environmentObject(authViewModel)
                }
                
                Spacer()
                
                // Toggle between Login and Register
                Button(action: {
                    withAnimation {
                        showingRegister.toggle()
                    }
                }) {
                    Text(showingRegister ? "Already have an account? Sign In" : "Don't have an account? Sign Up")
                        .foregroundColor(.blue)
                }
                .padding(.bottom, 20)
            }
            .padding()
            .navigationBarHidden(true)
        }
    }
}

struct LoginFormView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Sign In")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                TextField("Email", text: Binding(
                    get: { authViewModel.state.loginEmail },
                    set: { authViewModel.handle(.updateLoginEmail($0)) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                
                SecureField("Password", text: Binding(
                    get: { authViewModel.state.loginPassword },
                    set: { authViewModel.handle(.updateLoginPassword($0)) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            if let errorMessage = authViewModel.state.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: {
                authViewModel.handle(.login(
                    email: authViewModel.state.loginEmail,
                    password: authViewModel.state.loginPassword
                ))
            }) {
                if authViewModel.state.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Sign In")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(authViewModel.state.isLoading)
        }
    }
}

struct RegisterFormView: View {
    @EnvironmentObject private var authViewModel: AuthViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Sign Up")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                TextField("Name", text: Binding(
                    get: { authViewModel.state.registerName },
                    set: { authViewModel.handle(.updateRegisterName($0)) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextField("Email", text: Binding(
                    get: { authViewModel.state.registerEmail },
                    set: { authViewModel.handle(.updateRegisterEmail($0)) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                
                SecureField("Password", text: Binding(
                    get: { authViewModel.state.registerPassword },
                    set: { authViewModel.handle(.updateRegisterPassword($0)) }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            if let errorMessage = authViewModel.state.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button(action: {
                authViewModel.handle(.register(
                    name: authViewModel.state.registerName,
                    email: authViewModel.state.registerEmail,
                    password: authViewModel.state.registerPassword
                ))
            }) {
                if authViewModel.state.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Sign Up")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(10)
            .disabled(authViewModel.state.isLoading)
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
