//
//  OpenCageAPI.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 25.04.25.
//

struct OpenCageResponse: Decodable {
    let results: [OpenCageResult]
}

struct OpenCageResult: Decodable {
    let geometry: OpenCageGeometry
    let components: OpenCageComponents
    let annotations: OpenCageAnnotations
}

struct OpenCageAnnotations: Decodable {
    let OSM: OpenCageOSM?
}

struct OpenCageOSM: Decodable {
    let url: String
}

struct OpenCageGeometry: Decodable {
    let lat: Double
    let lng: Double
}

struct OpenCageComponents: Decodable {
    let city: String?
    let town: String?
    let village: String?
    let country: String?
}
