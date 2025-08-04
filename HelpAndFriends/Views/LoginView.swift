//
//  ContentView.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 13.04.25.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var loginViewModel: LoginViewModel
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible = false
    @State private var showRegisterView = false
    @State private var navigateToProfile: Bool = false
    @State private var initialProfileHasUnsavedChanges: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundView()
                
                VStack {
                    AnimateAppTitle()
                    
                    Image("AppLogoHelpAndFriends")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: .black.opacity(0.6), radius: 10, x: 0, y: 6)
                    Spacer()
                        .frame(height: 80)
                    TextField("Email", text: $email)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    ZStack{
                        HStack {
                            if isPasswordVisible {
                                TextField("Passwort", text: $password)
                                    .textFieldStyle(.roundedBorder)
                                    .padding(.horizontal)
                                
                            } else {
                                SecureField("Passwort", text: $password)
                                    .textFieldStyle(.roundedBorder)
                                    .padding(.horizontal)
                                
                            }
                        }
                        HStack{
                            Spacer()
                            Button(action: {
                                isPasswordVisible.toggle()
                            }) {
                                Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                                    .frame(width: 20, height: 20)
                            }
                            Spacer()
                                .frame(width: 25)
                        }
                    }
                    
                    if let errorMessage = loginViewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    Spacer()
                        .frame(height: 30)
                    //als Benutzer mit Mail und PW anmelden
                    Button(action: {
                        loginViewModel.loginUser(withEmail: email, password: password)
                        if loginViewModel.shouldNavigateToProfile {
                            navigateToProfile = true
                        }
                    }) {
                        Text("Login")
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 200, height: 35, alignment: .center)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                    .navigationDestination(isPresented: $navigateToProfile) {
                        ProfilView(hasUnsavedChanges: $initialProfileHasUnsavedChanges) 
                    }
                    
                    //als neuen Benutzer registrieren
                    Button(action: {
                        showRegisterView = true
                    }) {
                        Text("Neu registrieren")
                            .foregroundColor(.white)
                            .padding()
                    }
                }
                
            }
            .navigationDestination(isPresented: $showRegisterView) {
                RegisterView()
            }
            .alert(isPresented: $loginViewModel.showAlert) {
                Alert(title: Text("Konto gesperrt"), message: Text(loginViewModel.alertMessage), dismissButton: .default(Text("OK")))
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(LoginViewModel())
}

