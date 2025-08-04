//
//  RegisterView.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 15.04.25.
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject private var registerViewModel: RegisterViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var isPasswordVisible = false
    @State private var isPasswordConfirmationVisible = false
    @State private var agreedToTerms = false
    @State private var showTermsSheet = false
    
    var body: some View {
        ZStack {
            BackgroundView()
            ScrollView(.vertical, showsIndicators: false) {
                VStack {
                    Spacer()
                        .frame(height: 40)
                    Image("AppLogoHelpAndFriends")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 200, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: .black.opacity(0.6), radius: 10, x: 0, y: 6)
                    Spacer()
                        .frame(height: 80)
                    TextField("Email", text: $registerViewModel.email)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .textFieldStyle(.roundedBorder)
                        .padding(.horizontal)
                    ZStack(alignment: .trailing) {
                        if isPasswordVisible {
                            TextField("Passwort", text: $registerViewModel.password)
                                .textFieldStyle(.roundedBorder)
                                .padding(.horizontal)
                        } else {
                            SecureField("Passwort", text: $registerViewModel.password)
                                .textFieldStyle(.roundedBorder)
                                .padding(.horizontal)
                        }
                        Button(action: {
                            isPasswordVisible.toggle()
                        }) {
                            Image(systemName: isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(.gray)
                                .frame(width: 20, height: 20)
                        }
                        .padding(.trailing, 30)
                    }
                    ZStack(alignment: .trailing) {
                        if isPasswordConfirmationVisible {
                            TextField("Passwort bestätigen", text: $registerViewModel.passwordConfirmation)
                                .textFieldStyle(.roundedBorder)
                                .padding(.horizontal)
                        } else {
                            SecureField("Passwort bestätigen", text: $registerViewModel.passwordConfirmation)
                                .textFieldStyle(.roundedBorder)
                                .padding(.horizontal)
                        }
                        Button(action: {
                            isPasswordConfirmationVisible.toggle()
                        }) {
                            Image(systemName: isPasswordConfirmationVisible ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(.gray)
                                .frame(width: 20, height: 20)
                        }
                        .padding(.trailing, 30)
                    }
                    HStack {
                        Button(action: {
                            agreedToTerms.toggle()
                        }) {
                            Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(.gray)
                                .frame(width: 20, height: 20)
                        }
                        Text("Hiermit erkenne ich die ")
                            .font(.system(size: 14))
                        Button(action: {
                            showTermsSheet = true
                        }) {
                            Text("AGB's")
                                .font(.system(size: 14))
                                .foregroundColor(.blue)
                        }
                        Text(" an.")
                            .font(.system(size: 14))
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    
                    if let errorMessage = registerViewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    Spacer()
                        .frame(height: 30)
                    
                    Button(action: {
                        Task {
                            if await registerViewModel.registerUser() != nil {
                                dismiss()
                            }
                        }
                    }) {
                        Text("Registrieren")
                            .foregroundColor(.white)
                            .padding()
                            .frame(width: 300, height: 35, alignment: .center)
                            .background(registerViewModel.password != registerViewModel.passwordConfirmation || registerViewModel.email.isEmpty || registerViewModel.password.isEmpty || !agreedToTerms ? Color.gray : Color.green)
                            .cornerRadius(8)
                    }
                    .disabled(registerViewModel.password != registerViewModel.passwordConfirmation || registerViewModel.email.isEmpty || registerViewModel.password.isEmpty || !agreedToTerms)
                }
            }
            .padding(.top, 25)
            .navigationTitle("Registrieren")
            .sheet(isPresented: $showTermsSheet) {
                TermsAndConditionsView()
            }
            
        }
    }
}
#Preview {
    RegisterView()
        .environmentObject(RegisterViewModel())
}

