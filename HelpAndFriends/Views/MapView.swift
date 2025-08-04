//
//  MapView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 09.05.25.
//

import SwiftUI
import MapKit

struct MapView: View {
    @Binding var userSearchRadius: Double
    @Binding var userLatitude: Double?
    @Binding var userLongitude: Double?
    @Binding var region: MKCoordinateRegion
    @State private var mapCameraPosition: MapCameraPosition = .automatic
    
    var body: some View {
        Map(position: $mapCameraPosition){
            Marker(coordinate: region.center) {
                Text("Standort")
            }
            MapCircle(center: region.center, radius: CLLocationDistance(userSearchRadius * 1000))
                .foregroundStyle(.blue.opacity(0.60))
                .mapOverlayLevel(level: .aboveLabels)
        }
        .mapStyle(.hybrid)
        .onChange(of: [userLatitude, userLongitude]) { _, newValue in
            if let newLatitude = newValue[0], let newLongitude = newValue[1] {
                updateRegion()
            }
        }
        .onChange(of: userSearchRadius) { _, newRadius in
            adjustRegionForRadius(radius: newRadius)
        }
    }
    
    private func updateRegion() {
        if let lat = userLatitude, let lon = userLongitude {
            let center = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            let latDelta = (userSearchRadius * 2.2) / 111.0
            let lonDelta = (userSearchRadius * 2.2) / (111.0 * cos(center.latitude * .pi / 180.0))
            let span = MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
            
            let newRegion = MKCoordinateRegion(center: center, span: span)
            region = newRegion
            mapCameraPosition = .region(newRegion)
        }
    }
    
    private func adjustRegionForRadius(radius: Double) {
        if let lat = userLatitude, let lon = userLongitude {
            let center = CLLocationCoordinate2D(latitude: lat, longitude: lon)
            let latDelta = (radius * 2.2) / 111.0
            let lonDelta = (radius * 2.2) / (111.0 * cos(center.latitude * .pi / 180.0))
            let span = MKCoordinateSpan(latitudeDelta: latDelta, longitudeDelta: lonDelta)
            
            let newRegion = MKCoordinateRegion(center: center, span: span)
            region = newRegion
            mapCameraPosition = .region(newRegion)
        }
    }
}
