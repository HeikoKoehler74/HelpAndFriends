//
//  UserDetailView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 28.04.25.
//

import SwiftUI

struct UserDetailView: View {
    let user: FirestoreUser
    var onClose: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Benutzerdetails")
                    .font(.title)
                    .padding(.bottom, 8)
                
                Text("Email: \(user.email)")
                Text("Benutzername: \(user.userName)")
                Text("Registrierungsdatum: \(user.registrationDate.formatted())")
                Text("Geburtstag: \(user.birthday.formatted())")
                Text("Erster Login: \(user.isFirstLogin ? "Ja" : "Nein")")
                Text("Rolle: \(user.role)")
                Text("Geschlecht: \(user.gender)")
                Text("Suchradius: \(user.searchRadius)")
                Text("Postleitzahl: \(user.zipCode)")
                Text("Stadt: \(user.city ?? "N/A")")
                Text("Land: \(user.country ?? "N/A")")
                Text("Konto Status: \(user.isAccountBanned ? "Gesperrt" : "Aktiv")")
                    .foregroundColor(user.isAccountBanned ? .red : .green)
                if let latitude = user.latitude, let longitude = user.longitude {
                    Text("Koordinaten: \(latitude), \(longitude)")
                }
                if let osmURL = user.osmURL {
                    Text("OSM URL: \(osmURL)")
                }
                Button("Schließen", action: onClose)
                    .padding(.top, 16)
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            .padding()
        }
    }
}
#Preview {
    let dummyUser = FirestoreUser(id: "dummyId", email: "dummy@example.com", userName: "DummyUser", registrationDate: Date(), birthday: Date(), isFirstLogin: false, role: "user", gender: "male", searchRadius: 50, zipCode: "75031", latitude: 0.0, longitude: 0.0, minLatitude: 1.0, maxLatitude: 1.0, minLongitude: 1.0, maxLongitude: 1.0,city: "DummyCity", country: "DummyCountry", osmURL: nil, isAccountBanned: false)
    UserDetailView(user: dummyUser, onClose: {})
}
