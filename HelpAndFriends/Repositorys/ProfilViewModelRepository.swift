//
//  ProfilViewModelRepository.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 22.04.25.
//

import FirebaseFirestore
import CoreLocation

protocol ProfilViewModelRepositoryProtocol {
    func checkIfUserNameExists(userName: String) async throws -> Bool
    func updateProfileData(
        userId: String,
        userName: String?,
        birthday: Date?,
        zipCode: String?,
        searchRadius: Double?,
        gender: String?,
        city: String?,
        country: String?,
        osmURL: String?,
        latitude: Double?,
        longitude: Double?,
        minLatitude: Double?,
        maxLatitude: Double?,
        minLongitude: Double?,
        maxLongitude: Double?
    ) async throws
    func getCityAndCountry(forZipCode zipCode: String) async throws -> (city: String, country: String, updateLatitude: Double, updateLongitude: Double, osmURL: String?)?
}

class ProfilViewModelRepository: ProfilViewModelRepositoryProtocol {
    private let database = Firestore.firestore()
    private let apiKey = APIKeys.openCageData
    
    func checkIfUserNameExists(userName: String) async throws -> Bool {
        let snapshot = try await database.collection("users")
            .whereField("userName", isEqualTo: userName)
            .getDocuments()
        return !snapshot.isEmpty
    }
    
    func updateProfileData(
        userId: String,
        userName: String?,
        birthday: Date?,
        zipCode: String?,
        searchRadius: Double?,
        gender: String?,
        city: String?,
        country: String?,
        osmURL: String?,
        latitude: Double?,
        longitude: Double?,
        minLatitude: Double?,
        maxLatitude: Double?,
        minLongitude: Double?,
        maxLongitude: Double?
    ) async throws {
        var data: [String: Any] = [:]
        
        if let userName = userName { data["userName"] = userName }
        if let birthday = birthday { data["birthday"] = Timestamp(date: birthday) }
        if let zipCode = zipCode { data["zipCode"] = zipCode }
        if let searchRadius = searchRadius { data["searchRadius"] = searchRadius }
        if let gender = gender { data["gender"] = gender }
        if let city = city { data["city"] = city }
        if let country = country { data["country"] = country }
        if let osmURL = osmURL { data["osmURL"] = osmURL }
        
        if let latitude = latitude { data["latitude"] = latitude } else { data["latitude"] = NSNull() }
        if let longitude = longitude { data["longitude"] = longitude } else { data["longitude"] = NSNull() }
        if let minLatitude = minLatitude { data["minLatitude"] = minLatitude } else { data["minLatitude"] = NSNull() }
        if let maxLatitude = maxLatitude { data["maxLatitude"] = maxLatitude } else { data["maxLatitude"] = NSNull() }
        if let minLongitude = minLongitude { data["minLongitude"] = minLongitude } else { data["minLongitude"] = NSNull() }
        if let maxLongitude = maxLongitude { data["maxLongitude"] = maxLongitude } else { data["maxLongitude"] = NSNull() }
        
        data["isFirstLogin"] = false
        
        try await database.collection("users").document(userId).updateData(data)
    }
    
    func getCityAndCountry(forZipCode zipCode: String) async throws -> (city: String, country: String, updateLatitude: Double, updateLongitude: Double, osmURL: String?)? {
        guard let url = URL(string: "https://api.opencagedata.com/geocode/v1/json?q=\(zipCode),de&key=\(apiKey)&limit=1") else {
            return nil
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            let result = try decoder.decode(OpenCageResponse.self, from: data)
            
            if let firstResult = result.results.first {
                if let city = firstResult.components.city ?? firstResult.components.town ?? firstResult.components.village,
                   let country = firstResult.components.country {
                    let updateLatitude = firstResult.geometry.lat
                    let updateLongitude = firstResult.geometry.lng
                    let osmURLToPrint = firstResult.annotations.OSM?.url
                    return (city: city, country: country, updateLatitude: updateLatitude, updateLongitude: updateLongitude, osmURL: firstResult.annotations.OSM?.url)
                } else {
                    return nil
                }
            } else {
                return nil
            }
        } catch {
            throw error
        }
    }
    
    private func getCoordinates(forZipCode zipCode: String) async throws -> CLLocationCoordinate2D? {
        guard let url = URL(string: "https://api.opencagedata.com/geocode/v1/json?q=\(zipCode),de&key=\(apiKey)&limit=1") else {
            return nil
        }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            let result = try decoder.decode(OpenCageResponse.self, from: data)
            
            if let firstResult = result.results.first {
                let latitude = firstResult.geometry.lat
                let longitude = firstResult.geometry.lng
                return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            } else {
                return nil
            }
        } catch {
            return nil
        }
    }
}
