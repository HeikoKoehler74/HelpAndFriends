//
//  ProfilView.swift
//  Abschlussprojekt
//
//  Created by Heiko Köhler on 15.04.25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore
import MapKit

struct ProfilView: View {
    @EnvironmentObject private var loginViewModel: LoginViewModel
    @StateObject private var viewModel: ProfilViewModel
    @State private var navigateToMainView: Bool = false
    @FocusState private var userNameFocused: Bool
    @FocusState private var zipCodeFocused: Bool
    @State private var region: MKCoordinateRegion
    @State private var showingSaveAlert: Bool = false
    @State private var saveAlertMessage: String = ""
    @State private var showingUnsavedChangesAlert: Bool = false
    @Binding private var hasUnsavedChanges: Bool
    
    init(hasUnsavedChanges: Binding<Bool>) {
        _viewModel = StateObject(wrappedValue: ProfilViewModel(userId: Auth.auth().currentUser?.uid ?? ""))
        _region = State(initialValue: MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 49.1347417, longitude: 8.8887438),
            span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
        ))
        _hasUnsavedChanges = hasUnsavedChanges
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundView()
                VStack {
                    HStack {
                        Text(viewModel.isFirstLogin ? "Willkommen! Bitte vervollständige dein Profil." : "Dein Profil")
                            .font(.headline)
                            .padding()
                        Spacer()
                        Button {
                            Task { @MainActor in
                                guard viewModel.isSaveButtonEnabled else {
                                    if !viewModel.isUserNameValid || viewModel.userName.isEmpty {
                                        self.saveAlertMessage = "Speichern nicht möglich: Benutzername ist ungültig oder fehlt."
                                    } else if !viewModel.isBirthdayValid {
                                        self.saveAlertMessage = "Speichern nicht möglich: Geburtstag ist ungültig (mindestens 16 Jahre)."
                                    } else if !viewModel.isZipCodeValid || viewModel.zipCode.isEmpty {
                                        self.saveAlertMessage = "Speichern nicht möglich: Bitte geben Sie eine gültige PLZ ein und prüfen Sie diese."
                                    } else if viewModel.isZipCodeValidationInProgress {
                                        self.saveAlertMessage = "Speichern nicht möglich: PLZ wird noch geprüft. Bitte warten."
                                    }
                                    else {
                                        self.saveAlertMessage = "Speichern nicht möglich: Bitte prüfen Sie Ihre Eingaben."
                                    }
                                    self.showingSaveAlert = true
                                    return
                                }
                                await viewModel.saveProfile()
                            }
                        } label: {
                            Image(systemName: "square.and.arrow.down.fill")
                                .imageScale(.large)
                        }
                        .disabled(!viewModel.isSaveButtonEnabled || viewModel.isZipCodeValidationInProgress)
                        .padding(.trailing)
                        .alert(isPresented: $showingSaveAlert) {
                            Alert(
                                title: Text("Speichern"),
                                message: Text(saveAlertMessage),
                                dismissButton: .default(Text("OK")) {
                                    showingSaveAlert = false
                                })
                        }
                    }
                    
                    List {
                        Section(header: Text("Benutzername")) {
                            VStack(alignment: .leading) {
                                HStack {
                                    TextField("Benutzername", text: $viewModel.userName)
                                        .multilineTextAlignment(.leading)
                                        .focused($userNameFocused)
                                        .disabled(!viewModel.isFirstLogin)
                                        .onChange(of: viewModel.userName) { _, newValue in
                                            Task { await viewModel.validateUserName() }
                                            hasUnsavedChanges = true
                                        }
                                    Spacer()
                                    if viewModel.userNameMessage != nil {
                                        Image(systemName: viewModel.isUserNameValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                            .foregroundColor(viewModel.isUserNameValid ? .green : .red)
                                    }
                                }
                                if let message = viewModel.userNameMessage {
                                    Text(message)
                                        .font(.caption)
                                        .foregroundColor(viewModel.isUserNameValid ? .green : .red)
                                }
                            }
                        }
                        
                        Section(header: Text("Geburtstag")) {
                            VStack(alignment: .leading) {
                                HStack {
                                    DatePicker("", selection: $viewModel.birthday, displayedComponents: .date)
                                        .labelsHidden()
                                        .multilineTextAlignment(.leading)
                                        .disabled(!viewModel.isFirstLogin)
                                        .onChange(of: viewModel.birthday) { _, newValue in
                                            viewModel.validateBirthday()
                                            hasUnsavedChanges = true
                                        }
                                    Spacer()
                                    if viewModel.birthdayMessage != nil {
                                        Image(systemName: viewModel.isBirthdayValid ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                                            .foregroundColor(viewModel.isBirthdayValid ? .green : .red)
                                    }
                                }
                                if let message = viewModel.birthdayMessage {
                                    Text(message)
                                        .font(.caption)
                                        .foregroundColor(viewModel.isBirthdayValid ? .green : .red)
                                }
                            }
                        }
                        
                        Section(header: Text("Geschlecht"))  {
                            Picker("Geschlecht", selection: $viewModel.gender) {
                                Text("Mann").tag("Mann")
                                Text("Frau").tag("Frau")
                                Text("Divers").tag("Divers")
                            }
                            .pickerStyle(.segmented)
                            .onChange(of: viewModel.gender) { _, newValue in
                                hasUnsavedChanges = true
                            }
                        }
                        
                        Section(header: Text("Postleitzahl")) {
                            VStack(alignment: .leading) {
                                HStack {
                                    TextField("PLZ", text: $viewModel.zipCode)
                                        .multilineTextAlignment(.leading)
                                        .focused($zipCodeFocused)
                                        .keyboardType(.numberPad)
                                        .onChange(of: viewModel.zipCode) { _, newValue in
                                            viewModel.isZipCodeValid = false
                                            viewModel.zipCodeMessage = nil
                                            viewModel.city = nil
                                            viewModel.country = nil
                                            viewModel.updateLatitude = nil
                                            viewModel.updateLongitude = nil
                                            viewModel.osmURL = nil
                                            
                                            hasUnsavedChanges = true
                                        }
                                    Spacer()
                                    if viewModel.isZipCodeValidationInProgress {
                                        ProgressView()
                                    } else if viewModel.isZipCodeValid {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    } else if !viewModel.zipCode.isEmpty {
                                        Button("Prüfen") {
                                            Task { await viewModel.validateZipCode() }
                                            zipCodeFocused = false
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                        .disabled(viewModel.zipCode.isEmpty)
                                    }
                                }
                                if let message = viewModel.zipCodeMessage {
                                    Text(message)
                                        .font(.caption)
                                        .foregroundColor(viewModel.isZipCodeValid ? .green : .red)
                                }
                                if let city = viewModel.city, let country = viewModel.country, viewModel.isZipCodeValid {
                                    Text("\(city), \(country)")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        
                        Section(header: Text("Suchradius")) {
                            HStack {
                                Text("Umkreis")
                                Spacer()
                                Text("\(Int(viewModel.searchRadius)) km")
                            }
                            Slider(value: $viewModel.searchRadius, in: 0...100, step: 1)
                                .onChange(of: viewModel.searchRadius) { _, newRadius in
                                    hasUnsavedChanges = true
                                    
                                    if let lat = viewModel.updateLatitude ?? viewModel.latitude, let lon = viewModel.updateLongitude ?? viewModel.longitude {
                                        let latitudeSpan = newRadius / 111.32 * 2
                                        let longitudeSpan = newRadius / max(0.001, (111.32 * cos((lat * .pi / 180)))) * 2
                                        let span = MKCoordinateSpan(latitudeDelta: latitudeSpan, longitudeDelta: longitudeSpan)
                                        let clampedSpan = MKCoordinateSpan(latitudeDelta: min(180.0, max(0.001, span.latitudeDelta)),
                                                                           longitudeDelta: min(360.0, max(0.001, span.longitudeDelta)))
                                        region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: lat, longitude: lon), span: clampedSpan)
                                    }
                                    
                                }
                        }
                        
                        let currentLatitude = viewModel.updateLatitude ?? viewModel.latitude
                        let currentLongitude = viewModel.updateLongitude ?? viewModel.longitude
                        
                        
                        if viewModel.profileDataLoaded && (viewModel.isZipCodeValid || (viewModel.latitude != nil && viewModel.longitude != nil)) && (currentLatitude != nil && currentLongitude != nil) {
                            Section(header: Text("Standort auf der Karte")) {
                                MapView(
                                    userSearchRadius: $viewModel.searchRadius,
                                    userLatitude: Binding(get: { currentLatitude ?? 0 }, set: { _ in }),
                                    userLongitude: Binding(get: { currentLongitude ?? 0 }, set: { _ in }),
                                    region: $region
                                )
                                .frame(height: 300)
                            }
                            .onChange(of: viewModel.updateLatitude) { _, lat in
                                if let newLat = lat, let lon = viewModel.updateLongitude ?? viewModel.longitude {
                                    let center = CLLocationCoordinate2D(latitude: newLat, longitude: lon)
                                    let span = region.span
                                    region = MKCoordinateRegion(center: center, span: span)
                                } else if lat == nil && (viewModel.longitude == nil || viewModel.updateLongitude == nil) {
                                    region = MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 49.1347417, longitude: 8.8887438),
                                        span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                                    )
                                }
                            }
                            .onChange(of: viewModel.updateLongitude) { _, lon in
                                if let newLon = lon, let lat = viewModel.updateLatitude ?? viewModel.latitude {
                                    let center = CLLocationCoordinate2D(latitude: lat, longitude: newLon)
                                    let span = region.span
                                    region = MKCoordinateRegion(center: center, span: span)
                                } else if lon == nil && (viewModel.latitude == nil || viewModel.updateLatitude == nil) {
                                    region = MKCoordinateRegion(
                                        center: CLLocationCoordinate2D(latitude: 49.1347417, longitude: 8.8887438),
                                        span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                                    )
                                }
                            }
                        }
                        
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .font(.caption)
                                .padding(.horizontal)
                        }
                        
                        Button {
                            if hasUnsavedChanges {
                                showingUnsavedChangesAlert = true
                            } else {
                                loginViewModel.logout()
                            }
                        } label: {
                            HStack {
                                Image(systemName: "door.left.hand.open")
                                    .foregroundColor(.red)
                                Text("Ausloggen")
                                    .foregroundColor(.red)
                                    .frame(maxWidth: 150, alignment: .center)
                            }
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                        }
                        .padding(.horizontal)
                        .alert(isPresented: $showingUnsavedChangesAlert) {
                            Alert(
                                title: Text("Ungespeicherte Änderungen"),
                                message: Text("Du hast Änderungen im Profil vorgenommen, die noch nicht gespeichert wurden. Möchtest du dich wirklich ausloggen, ohne zu speichern?"),
                                primaryButton: .destructive(Text("Ohne Speichern ausloggen")) {
                                    loginViewModel.logout()
                                },
                                secondaryButton: .cancel(Text("Abbrechen")) {
                                    showingUnsavedChangesAlert = false
                                }
                            )
                        }
                    }
                    .scrollContentBackground(.hidden)
                }
                .navigationBarBackButtonHidden(true)
                .navigationDestination(isPresented: $navigateToMainView) {
                    NavigatorView()
                }
            }
        }
        .onAppear {
            viewModel.loadProfileData {
                self.hasUnsavedChanges = false
                if let lat = viewModel.updateLatitude ?? viewModel.latitude, let lon = viewModel.updateLongitude ?? viewModel.longitude {
                    let center = CLLocationCoordinate2D(latitude: lat, longitude: lon)
                    let initialRadius = viewModel.searchRadius > 0 ? viewModel.searchRadius : 10
                    let latitudeSpan = initialRadius / 111.32 * 2
                    let longitudeSpan = initialRadius / max(0.001, (111.32 * cos((lat * .pi / 180)))) * 2
                    let span = MKCoordinateSpan(latitudeDelta: latitudeSpan, longitudeDelta: longitudeSpan)
                    let clampedSpan = MKCoordinateSpan(latitudeDelta: min(180.0, max(0.001, span.latitudeDelta)),
                                                       longitudeDelta: min(360.0, max(0.001, span.longitudeDelta)))
                    self.region = MKCoordinateRegion(center: center, span: clampedSpan)
                } else {
                    self.region = MKCoordinateRegion(
                        center: CLLocationCoordinate2D(latitude: 49.1347417, longitude: 8.8887438),
                        span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                    )
                }
            }
        }
        
        .onChange(of: viewModel.profileSaved) { _, isSaved in
            if isSaved {
                saveAlertMessage = "Profildaten wurden aktualisiert"
                showingSaveAlert = true
                hasUnsavedChanges = false
                if viewModel.isFirstLogin {
                    navigateToMainView = true
                }
                viewModel.profileSaved = false
            }
        }
        .onChange(of: viewModel.updateLongitude) { _, lon in
            if let newLon = lon, let lat = viewModel.updateLatitude ?? viewModel.latitude {
                let center = CLLocationCoordinate2D(latitude: lat, longitude: newLon)
                let span = region.span
                region = MKCoordinateRegion(center: center, span: span)
            } else if lon == nil && (viewModel.latitude == nil || viewModel.updateLatitude == nil) {
                region = MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: 49.1347417, longitude: 8.8887438),
                    span: MKCoordinateSpan(latitudeDelta: 0.2, longitudeDelta: 0.2)
                )
            }
        }
        .onDisappear {
            if viewModel.profileSaved {
                Task { @MainActor in
                    if let userId = Auth.auth().currentUser?.uid {
                        do {
                            loginViewModel.user = try await Firestore.firestore().collection("users").document(userId).getDocument(as: FirestoreUser.self)
                        } catch {
                            print("ProfilView onDisappear: Fehler beim Aktualisieren von loginViewModel.user: \(error.localizedDescription)")
                        }
                    } else {
                        print("ProfilView onDisappear: Kein aktueller Benutzer für Aktualisierung von loginViewModel.user.")
                    }
                }
            }
        }
    }
}

//#Preview {
//    ProfilView()
//        .environmentObject(LoginViewModel())
//        .onAppear {
//                    if FirebaseApp.app() == nil {
//                        FirebaseApp.configure()
//                    }
//                }
//}
