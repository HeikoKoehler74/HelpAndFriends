//
//  CheckboxView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 07.05.25.
//

import SwiftUI

struct CheckboxView: View {
    let label: String
    let isSelected: Bool
    let action: (Bool) -> Void
    
    var body: some View {
        HStack {
            Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                .foregroundColor(isSelected ? .accentColor : .gray)
                .onTapGesture {
                    action(!isSelected)
                }
            
            Text(label)
        }
        .onTapGesture {
            action(!isSelected)
        }
    }
}

#Preview {
    CheckboxView(label: "Tiere", isSelected: true, action: { isChecked in
        print("Checkbox ist jetzt: \(isChecked)")
    })
}
