//
//  ProfilViewModel.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import SwiftUI
import FirebaseFirestore
import Combine

@MainActor
class ProfilViewModel: ObservableObject {
    @Published var userName: String = ""
    @Published var birthday: Date = Date()
    @Published var zipCode: String = "" {
        didSet {
            zipCodeMessage = nil
            city = nil
            country = nil
            osmURL = nil
            updateLatitude = nil
            updateLongitude = nil
            if zipCode.isEmpty {
                latitude = nil
                longitude = nil
            }
        }
    }
    
    @Published var searchRadius: Double = 50.0 {
        didSet {
            calculateBoundingBox()
        }
    }
    
    @Published var gender: String = "Mann"
    @Published var userNameMessage: String?
    @Published var birthdayMessage: String?
    @Published var zipCodeMessage: String?
    @Published var city: String?
    @Published var country: String?
    @Published var osmURL: String?
    
    @Published var latitude: Double?
    @Published var longitude: Double?
    @Published var updateLatitude: Double? {
        didSet {
            calculateBoundingBox()
        }
    }
    @Published var updateLongitude: Double? {
        didSet {
            calculateBoundingBox()
        }
    }
    
    @Published var minLatitude: Double?
    @Published var maxLatitude: Double?
    @Published var minLongitude: Double?
    @Published var maxLongitude: Double?
    
    @Published var isUserNameValid: Bool = false
    @Published var isBirthdayValid: Bool = false
    @Published var isZipCodeValid: Bool = false
    
    @Published var errorMessage: String?
    @Published var profileSaved: Bool = false
    @Published var isFirstLogin: Bool = true
    @Published var profileDataLoaded: Bool = false
    
    @Published var isZipCodeValidationInProgress: Bool = false
    
    var isSaveButtonEnabled: Bool {
        !userName.isEmpty && isUserNameValid && isBirthdayValid && !zipCode.isEmpty && isZipCodeValid && !isZipCodeValidationInProgress
    }
    
    private let repository: ProfilViewModelRepositoryProtocol
    private let userId: String
    private var db = Firestore.firestore()
    private var cancellables = Set<AnyCancellable>()
    
    
    init(userId: String, repository: ProfilViewModelRepositoryProtocol = ProfilViewModelRepository()) {
        self.userId = userId
        self.repository = repository
        
        $searchRadius
            .sink { [weak self] _ in
                self?.calculateBoundingBox()
            }
            .store(in: &cancellables)
    }
    
    deinit {
        cancellables.removeAll()
    }
    
    private func calculateBoundingBox() {
        guard let lat = updateLatitude ?? latitude,
              let lon = updateLongitude ?? longitude,
              searchRadius > 0 else {
            minLatitude = nil
            maxLatitude = nil
            minLongitude = nil
            maxLongitude = nil
            return
        }
        
        
        let latitudinalDegreesPerimeter = 1.0 / 111.32
        let latitudeDelta = searchRadius * latitudinalDegreesPerimeter
        let longitudeDelta = searchRadius * longitudinalDegreesPerimeter(forLatitude: lat)
        
        minLatitude = lat - latitudeDelta
        maxLatitude = lat + latitudeDelta
        minLongitude = lon - longitudeDelta
        maxLongitude = lon + longitudeDelta
    }
    
    private func longitudinalDegreesPerimeter(forLatitude latitude: Double) -> Double {
        let earthCircumferenceAtEquator = 40075.0
        let scaleFactor = cos(latitude * .pi / 180.0)
        if scaleFactor.isZero {
            return Double.greatestFiniteMagnitude
        }
        let circumferenceAtLatitude = earthCircumferenceAtEquator * scaleFactor
        return 360.0 / circumferenceAtLatitude
    }
    
    
    func validateUserName() async {
        if userName.isEmpty {
            userNameMessage = nil
            isUserNameValid = false
            return
        }
        do {
            let exists = try await repository.checkIfUserNameExists(userName: userName)
            
            DispatchQueue.main.async { @MainActor in
                if exists {
                    Task { @MainActor in
                        do {
                            let existingUserDocument = try await Firestore.firestore().collection("users").document(self.userId).getDocument()
                            if let existingUserData = existingUserDocument.data(), let existingUserName = existingUserData["userName"] as? String, existingUserName == self.userName {
                                self.userNameMessage = "Benutzername ist verfügbar."
                                self.isUserNameValid = true
                            } else {
                                self.userNameMessage = "Benutzername ist bereits vergeben."
                                self.isUserNameValid = false
                            }
                        } catch {
                            self.errorMessage = "Fehler bei der Benutzername-Prüfung: \(error.localizedDescription)"
                            self.userNameMessage = "Fehler bei der Benutzername-Prüfung."
                            self.isUserNameValid = false
                        }
                    }
                } else {
                    self.userNameMessage = "Benutzername ist verfügbar."
                    self.isUserNameValid = true
                }
            }
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Fehler bei der Benutzername-Prüfung: \(error.localizedDescription)"
                self.userNameMessage = "Fehler bei der Benutzername-Prüfung."
                self.isUserNameValid = false
            }
        }
    }
    
    func validateZipCode() async {
        DispatchQueue.main.async {
            self.isZipCodeValidationInProgress = true
            self.isZipCodeValid = false
            self.zipCodeMessage = "PLZ wird geprüft..."
        }
        guard !zipCode.isEmpty else {
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                self.zipCodeMessage = nil
                self.isZipCodeValid = false
            }
            return
        }
        
        do {
            let locationData = try await repository.getCityAndCountry(forZipCode: zipCode)
            
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                
                if let location = locationData {
                    self.city = location.city
                    self.country = location.country
                    self.updateLatitude = location.updateLatitude
                    self.updateLongitude = location.updateLongitude
                    self.osmURL = location.osmURL
                    self.zipCodeMessage = nil
                    self.isZipCodeValid = true
                    
                } else {
                    self.zipCodeMessage = "Ungültige PLZ gefunden."
                    self.city = nil
                    self.country = nil
                    self.updateLatitude = nil
                    self.updateLongitude = nil
                    self.osmURL = nil
                    self.isZipCodeValid = false
                }
                self.errorMessage = nil
                
            }
        } catch {
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                self.zipCodeMessage = "Fehler bei der PLZ-Prüfung."
                self.errorMessage = "Fehler beim Abrufen von PLZ-Informationen: \(error.localizedDescription)"
                self.city = nil
                self.country = nil
                self.updateLatitude = nil
                self.updateLongitude = nil
                self.osmURL = nil
                self.isZipCodeValid = false
            }
        }
    }
    
    func validateBirthday() {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let sixteenYearsAgo = calendar.date(byAdding: .year, value: -16, to: today)!
        
        if birthday > sixteenYearsAgo {
            birthdayMessage = "Du musst mindestens 16 Jahre alt sein."
            isBirthdayValid = false
        } else {
            birthdayMessage = "Geburtstag ist gültig."
            isBirthdayValid = true
        }
    }
    
    func saveProfile() async {
        errorMessage = nil
        guard isSaveButtonEnabled else {
            DispatchQueue.main.async {
                if self.isZipCodeValidationInProgress {
                    self.errorMessage = "Bitte warten Sie, bis die PLZ geprüft wurde."
                } else {
                    if !self.isUserNameValid { self.errorMessage = "Bitte überprüfen Sie Ihren Benutzernamen." }
                    else if !self.isBirthdayValid { self.errorMessage = "Bitte überprüfen Sie Ihr Geburtsdatum." }
                    else if !self.isZipCodeValid { self.errorMessage = "Bitte geben Sie eine gültige PLZ ein und prüfen Sie diese." }
                    else { self.errorMessage = "Bitte überprüfen Sie Ihre Eingaben." }
                }
            }
            Task { @MainActor in
                await self.validateUserName()
                self.validateBirthday()
            }
            return
        }
        guard let latitudeToSave = updateLatitude, let longitudeToSave = updateLongitude else {
            DispatchQueue.main.async {
                self.errorMessage = "Ein interner Fehler ist aufgetreten: Koordinaten konnten nicht ermittelt werden."
            }
            return
        }
        
        do {
            try await repository.updateProfileData(
                userId: userId,
                userName: userName,
                birthday: birthday,
                zipCode: zipCode,
                searchRadius: searchRadius,
                gender: gender,
                city: city,
                country: country,
                osmURL: osmURL,
                latitude: latitudeToSave,
                longitude: longitudeToSave,
                minLatitude: minLatitude,
                maxLatitude: maxLatitude,
                minLongitude: minLongitude,
                maxLongitude: maxLongitude
            )
            
            DispatchQueue.main.async {
                self.profileSaved = true
                self.errorMessage = nil
                self.latitude = latitudeToSave
                self.longitude = longitudeToSave
                self.isFirstLogin = false
            }
            
        } catch {
            DispatchQueue.main.async {
                self.errorMessage = "Fehler beim Speichern des Profils: \(error.localizedDescription)"
                self.profileSaved = false
            }
        }
    }
    
    func loadProfileData(completion: @escaping () -> Void) {
        profileDataLoaded = false
        
        db.collection("users").document(userId).getDocument { [weak self] documentSnapshot, error in
            guard let self = self else {
                DispatchQueue.main.async { completion() }
                return
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.errorMessage = "Fehler beim Laden des Profils: \(error.localizedDescription)"
                    self.profileDataLoaded = true
                    completion()
                }
                return
            }
            
            guard let document = documentSnapshot, document.exists else {
                DispatchQueue.main.async {
                    self.isFirstLogin = true
                    self.profileDataLoaded = true
                    self.userName = ""
                    self.birthday = Date()
                    self.gender = "Mann"
                    self.zipCode = ""
                    self.searchRadius = 50.0
                    self.updateLatitude = nil
                    self.updateLongitude = nil
                    self.city = nil
                    self.country = nil
                    self.latitude = nil
                    self.longitude = nil
                    self.osmURL = nil
                    self.isUserNameValid = false
                    self.isBirthdayValid = false
                    self.isZipCodeValid = false
                    self.calculateBoundingBox()
                    
                    completion()
                }
                return
            }
            let data = document.data()
            
            DispatchQueue.main.async {
                self.userName = data?["userName"] as? String ?? ""
                self.birthday = (data?["birthday"] as? Timestamp)?.dateValue() ?? Date()
                self.gender = data?["gender"] as? String ?? "Mann"
                self.zipCode = data?["zipCode"] as? String ?? ""
                self.searchRadius = data?["searchRadius"] as? Double ?? 50.0
                
                self.latitude = data?["latitude"] as? Double
                self.longitude = data?["longitude"] as? Double
                
                self.city = data?["city"] as? String
                self.country = data?["country"] as? String
                self.osmURL = data?["osmURL"] as? String
                
                self.isFirstLogin = data?["isFirstLogin"] as? Bool ?? true
                
                self.minLatitude = data?["minLatitude"] as? Double
                self.maxLatitude = data?["maxLatitude"] as? Double
                self.minLongitude = data?["minLongitude"] as? Double
                self.maxLongitude = data?["maxLongitude"] as? Double
                
                
                self.errorMessage = nil
                self.profileDataLoaded = true
                
                Task { @MainActor in
                    await self.validateUserName()
                    self.validateBirthday()
                    await self.validateZipCodeForLoad(zipCode: self.zipCode)
                    
                    completion()
                }
            }
        }
    }
    
    
    private func validateZipCodeForLoad(zipCode: String) async {
        DispatchQueue.main.async {
            self.isZipCodeValidationInProgress = true
            self.isZipCodeValid = false
        }
        guard !zipCode.isEmpty else {
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                self.isZipCodeValid = false
                self.zipCodeMessage = nil
                self.city = nil
                self.country = nil
                self.updateLatitude = nil
                self.updateLongitude = nil
                self.osmURL = nil
                self.calculateBoundingBox()
            }
            return
        }
        
        do {
            let locationData = try await repository.getCityAndCountry(forZipCode: zipCode)
            
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                
                if let location = locationData {
                    self.city = location.city
                    self.country = location.country
                    self.updateLatitude = location.updateLatitude
                    self.updateLongitude = location.updateLongitude
                    self.osmURL = location.osmURL
                    self.zipCodeMessage = nil
                    self.isZipCodeValid = true
                    
                } else {
                    self.zipCodeMessage = "PLZ erfordert erneute Prüfung."
                    self.city = nil
                    self.country = nil
                    self.updateLatitude = nil
                    self.updateLongitude = nil
                    self.osmURL = nil
                    self.isZipCodeValid = false
                }
            }
        } catch {
            DispatchQueue.main.async {
                self.isZipCodeValidationInProgress = false
                self.zipCodeMessage = "Fehler bei der PLZ-Prüfung."
                self.errorMessage = "Fehler beim Laden der PLZ-Informationen: \(error.localizedDescription)"
                self.city = nil
                self.country = nil
                self.updateLatitude = nil
                self.updateLongitude = nil
                self.osmURL = nil
                self.isZipCodeValid = false
            }
        }
    }
}
