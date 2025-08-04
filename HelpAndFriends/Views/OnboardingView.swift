//
//  OnboardingView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 26.05.25.
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var loginViewModel: LoginViewModel
    @Binding var showOnboarding: Bool
    @Binding var doNotShowAgain: Bool
    @State private var currentPage = 0
    
    let actualPages: [OnboardingPageView] = [
        OnboardingPageView(imageName: "gassi", title: "Hilfe im Alltag finden", description: "Brauchst du Unterstützung beim Gassigehen, Tierbetreuung im Urlaub oder Hilfe in unerwarteten Situationen? Finde schnell und unkompliziert helfende Hände in deiner Nähe."),
        OnboardingPageView(imageName: "umzug", title: "Neue Heimat, neue Hilfe", description: "Gerade umgezogen oder brauchst du Unterstützung bei großen Projekten? Finde Nachbarn, die dir unter die Arme greifen und dir den Start erleichtern."),
        OnboardingPageView(imageName: "spiele", title: "Teile deine Leidenschaften", description: "Egal ob Spieleabende, Wanderungen oder neue Hobbys – entdecke Gleichgesinnte in deiner Nähe, um gemeinsame Interessen zu teilen und schöne Momente zu erleben."),
        OnboardingPageView(imageName: "handwerk", title: "Gemeinsam Projekte anpacken", description: "Du hast ein privates Bauprojekt und suchst Know-how oder helfende Hände? Vernetze dich mit erfahrenen Nachbarn, die dich mit Rat und Tat unterstützen – auf freundschaftlicher Basis."),
        OnboardingPageView(imageName: "freunde", title: "Freundschaften fürs Leben knüpfen", description: "Finde nicht nur Hilfe, sondern auch neue Bekanntschaften und echte Freunde in deiner Nachbarschaft. 'Help & Friends' verbindet Menschen und fördert eine starke Gemeinschaft – für gemeinsame Erlebnisse, die bleiben.")
    ]
    
    var body: some View {
        ZStack {
            BackgroundView()
            VStack {
                HStack {
                    Spacer()
                    Toggle(isOn: $doNotShowAgain) {
                        Text("Nicht wieder anzeigen")
                            .font(.footnote)
                            .foregroundColor(.white)
                    }
                    .toggleStyle(CheckboxToggleStyle())
                    .padding(.trailing, 20)
                }
                .padding(10)
                
                TabView(selection: $currentPage) {
                    ForEach(0..<actualPages.count, id: \.self) { index in
                        actualPages[index]
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                VStack {
                    HStack {
                        if currentPage < actualPages.count - 1 {
                            Button("Nächste") {
                                withAnimation {
                                    currentPage += 1
                                }
                            }
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 20)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(20)
                            .padding(.bottom, 10)
                        } else {
                            Button("App starten") {
                                showOnboarding = false
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 30)
                            .background(Color.green)
                            .cornerRadius(25)
                            .padding(.bottom, 10)
                        }
                    }
                    HStack {
                        ForEach(0..<actualPages.count, id: \.self) { index in
                            Circle()
                                .fill(currentPage == index ? Color.black.opacity(0.6) : Color.white.opacity(0.8))
                                .frame(width: 10, height: 10)
                        }
                    }
                    
                }
                .padding(.bottom, 30)
            }
        }
    }
}

struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(action: {
            configuration.isOn.toggle()
        }) {
            configuration.label
            HStack(spacing: 5) {
                Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square.fill")
                    .resizable()
                    .frame(width: 15, height: 15)
                    .foregroundColor(configuration.isOn ? .black : .white)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    OnboardingView(showOnboarding: .constant(true), doNotShowAgain: .constant(false))
        .environmentObject(LoginViewModel())
}
