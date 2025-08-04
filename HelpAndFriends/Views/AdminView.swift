//
//  AdminView.swift
//  HelpAndFriends
//
//  Created by Heiko Köhler on 25.04.25.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore

struct AdminView: View {
    @StateObject var adminViewModel = AdminViewModel()
    @StateObject var reportListViewModel = ReportListViewModel()
    
    var body: some View {
        ZStack {
            BackgroundView()
            VStack {
                Text("Adminbereich")
                    .font(.headline)
                    .padding()
                
                HStack {
                    TextField("Benutzer suchen (Username)", text: $adminViewModel.searchTerm)
                        .padding(.horizontal)
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    
                    Button("Suchen") {
                        Task {
                            await adminViewModel.searchUserByUsername()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(adminViewModel.isSearching)
                }
                .padding(.horizontal)
                
                if adminViewModel.isSearching {
                    ProgressView("Suchen...")
                        .padding()
                } else if let searchErrorMessage = adminViewModel.searchErrorMessage {
                    Text(searchErrorMessage)
                        .foregroundColor(.black)
                        .padding(.vertical, 5)
                } else if let searchedUser = adminViewModel.searchedUser {
                    
                    List {
                        HStack {
                            Text(searchedUser.userName)
                            Spacer()
                            Button("Details") {
                                Task {
                                    await adminViewModel.fetchUserDetails(userId: searchedUser.id)
                                }
                            }
                            .buttonStyle(.bordered)
                            Text(searchedUser.isAccountBanned ? "Gesperrt" : "Aktiv")
                                .foregroundColor(searchedUser.isAccountBanned ? .red : .green)
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button {
                                adminViewModel.initiateUserDisable(userId: searchedUser.id)
                            } label: {
                                Label(searchedUser.isAccountBanned ? "Entsperren" : "Sperren", systemImage: searchedUser.isAccountBanned ? "lock.open" : "lock")
                            }
                            .tint(searchedUser.isAccountBanned ? .green : .red)
                        }
                    }
                    .frame(height: 80)
                    .scrollContentBackground(.hidden)
                    .padding(.bottom)
                    
                    Divider()
                }
                
                if adminViewModel.isLoading {
                    ProgressView()
                } else if let errorMessage = adminViewModel.errorMessage {
                    Text(errorMessage)
                        .foregroundColor(.red)
                } else {
                    List {
                        ForEach(adminViewModel.users) { user in
                            HStack {
                                Text(user.email)
                                Spacer()
                                Button("Details") {
                                    Task {
                                        await adminViewModel.fetchUserDetails(userId: user.id)
                                    }
                                }
                                .buttonStyle(.bordered)
                                
                                Text(user.isAccountBanned ? "Gesperrt" : "Aktiv")
                                    .foregroundColor(user.isAccountBanned ? .red : .green)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    adminViewModel.initiateUserDisable(userId: user.id)
                                } label: {
                                    Label(user.isAccountBanned ? "Entsperren" : "Sperren", systemImage: user.isAccountBanned ? "lock.open" : "lock")
                                }
                                .tint(user.isAccountBanned ? .green : .red)
                            }
                        }
                    }
                    .frame(height: 250)
                    .scrollContentBackground(.hidden)
                    .padding(.bottom)
                }
                Divider()
                Text("Reports / Statistiken kommen hierhin")
                    .font(.headline)
                    .padding(.vertical, 5)
                HStack {
                    ForEach(ReportStatus.allCases, id: \.self) { status in
                        Button {
                            reportListViewModel.selectedReportStatus = status
                            reportListViewModel.filterReports() // Filter anwenden
                        } label: {
                            HStack {
                                Image(systemName: reportListViewModel.selectedReportStatus == status ? "checkmark.square.fill" : "square")
                                Text(reportListViewModel.statusTextAndColor(for: status).text)
                            }
                        }
                        .buttonStyle(.bordered)
                        .tint(reportListViewModel.selectedReportStatus == status ? .blue : .gray)
                    }
                }
                .padding(.horizontal)
                
                if reportListViewModel.isLoadingReports {
                    ProgressView("Reports werden geladen...")
                        .padding()
                } else if let reportError = reportListViewModel.reportErrorMessage {
                    Text(reportError)
                        .foregroundColor(.red)
                        .padding()
                } else if reportListViewModel.filteredReports.isEmpty {
                    Text("Keine Reports für diesen Status gefunden.")
                        .foregroundColor(.secondary)
                        .padding()
                }
                else {
                    List {
                        ForEach(reportListViewModel.filteredReports) { report in
                            ReportRowView(report: report)
                                .environmentObject(reportListViewModel)
                                .onTapGesture {
                                    reportListViewModel.selectedReportForDetails = report
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button {
                                        Task {
                                            await reportListViewModel.updateReportStatus(report: report, newStatus: .rejectedReport)
                                        }
                                    } label: {
                                        Label("Ablehnen", systemImage: "xmark.circle.fill")
                                    }
                                    .tint(.red)
                                    
                                    Button {
                                        Task {
                                            await reportListViewModel.updateReportStatus(report: report, newStatus: .agreedReport)
                                        }
                                    } label: {
                                        Label("Bestätigen", systemImage: "checkmark.circle.fill")
                                    }
                                    .tint(.green)
                                }
                        }
                    }
                    .frame(height: 220)
                    .scrollContentBackground(.hidden)
                }
                
                Spacer()
                
                NavigationLink {
                    SyntaxMiniGame()
                } label: {
                    Label("Pausengame", systemImage: "gamecontroller.fill")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.top, 10)
                .padding(.bottom, 10)
                
                
            }
            .onAppear {
                Task {
                    await adminViewModel.loadUsers()
                    await reportListViewModel.loadReports()
                }
            }
            .alert(isPresented: $adminViewModel.showingAlert) {
                Alert(
                    title: Text(adminViewModel.userToBanned != nil && adminViewModel.users.first(where: { $0.id == adminViewModel.userToBanned })?.isAccountBanned == false ? "Benutzer sperren" : "Benutzer entsperren"),
                    message: Text(adminViewModel.userToBanned != nil && adminViewModel.users.first(where: { $0.id == adminViewModel.userToBanned })?.isAccountBanned == false ? "Bist du sicher, dass du diesen Benutzer sperren möchtest?" : "Bist du sicher, dass du diesen Benutzer entsperren möchtest?"),
                    primaryButton: .destructive(Text(adminViewModel.userToBanned != nil && adminViewModel.users.first(where: { $0.id == adminViewModel.userToBanned })?.isAccountBanned == false ? "Sperren" : "Entsperren")) {
                        Task {
                            await adminViewModel.bannUser()
                        }
                    },
                    secondaryButton: .cancel() {
                        adminViewModel.userToBanned = nil
                    }
                )
            }
            .sheet(item: $adminViewModel.selectedUser) { user in
                UserDetailView(user: user) {
                    adminViewModel.selectedUser = nil
                }
            }
            .sheet(item: $reportListViewModel.selectedReportForDetails) { report in
                // NEU: Report Detail Sheet
                //                            ReportDetailSheet(report: report) {
                //                                reportListViewModel.selectedReportForDetails = nil
                //                            }
            }
            .onDisappear{
                adminViewModel.resetData()
            }
        }
    }
}

#Preview {
    AdminView()
}
