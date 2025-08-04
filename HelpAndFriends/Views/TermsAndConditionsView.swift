//
//  TermsAndConditionsView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 24.04.25.
//

import SwiftUI

struct TermsAndConditionsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                Text("Allgemeine Geschäftsbedingungen")
                    .font(.title)
                    .padding(.bottom)
                
                Text("1. Geltungsbereich")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text("Diese Allgemeinen Geschäftsbedingungen (im Folgenden 'AGB') regeln die Nutzung der App 'Help and Friends'.")
                    .padding(.bottom)
                
                Text("2. Leistungen")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text("Die App bietet eine Plattform zur Vermittlung von Hilfeleistungen...")
                    .padding(.bottom)
                
                Text("3.Datenschutz")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text("Es gelten unsere Datenschutzbestimmungen...")
                    .padding(.bottom)
                
                Text("4. Haftung")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text("Die Haftung ist auf ... beschränkt")
                    .padding(.bottom)
                
                Text("5. Schlussbestimmungen")
                    .font(.headline)
                    .padding(.bottom, 5)
                Text("Sollten einzelne Bestimmungen dieser AGB unwirksam sein...")
                    .padding(.bottom)
                
                
                Text("Vollständige AGB")
                    .font(.body)
                Text("Dies ist nur ein Auszug unserer AGB. Die vollständigen AGB finden Sie auf unserer Website unter [Link zu den AGBs].")
                    .padding(.bottom)
            }
            .padding()
        }
    }
}

#Preview {
    TermsAndConditionsView()
}
