//
//  WorkoutView.swift
//  GymGirlie
//
//  Created by Mia Sundman on 4/18/26.
//
import SwiftUI
internal import Combine

struct WorkoutView: View {
    @Binding var chosen: [String]
    @Binding var numberOfSets: [Int]
    @Binding var numberCompleted: [Int]
    @State var countdownTimer = 120
    @State var timerRunning = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    let samplePlaylist = SpotifyPlaylist(
            id: "sample_id",
            name: "Super Cool Playlist",
            totalTracks: 45,
            imageUrl: URL(string: "https://picsum.photos/100")
        )
    
    var body: some View {
        ZStack {
            Color(.pink)
                .opacity(0.1)
                .ignoresSafeArea()
            VStack {
                Image("bunny")
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 28))
                    .padding(.horizontal, 50)
                VStack(alignment: .leading) {
                    VStack(alignment: .leading, spacing: 12) {
                        if chosen.isEmpty {
                            Text("Nothing here, go pick some exercises!")
                        } else {
                            ForEach(chosen, id: \.self) { exercise in
                                HStack {
                                    //Counter
                                    let index: Int = chosen.firstIndex(of: exercise)!
                                    Image(systemName: numberCompleted[index] == numberOfSets[index] ? "checkmark.seal.fill" : "seal")
                                        .foregroundStyle(.pink)
                                    Text(exercise)
                                    Spacer()
                                    Button {
                                        if !(numberCompleted[index] == 0) {
                                            numberCompleted[index] -= 1
                                        }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .foregroundStyle(.pink)
                                    }
                                    .buttonStyle(.borderless)
                                    Text("\(numberCompleted[index]) out of \(numberOfSets[index])")
                                    Button {
                                        if !(numberCompleted[index] == numberOfSets[index]) {
                                            numberCompleted[index] += 1
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                    }
                                    .buttonStyle(.borderless)
                                }
                                if exercise != chosen.last {
                                    Divider()
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))                     .foregroundStyle(.pink)
                    .opacity(0.8)
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 30)
                //Timer and Playlist
                HStack {
                    VStack {
                        @State var countdownTimerSeconds = countdownTimer % 60
                        @State var countdownTimerMinutes = (countdownTimer - countdownTimerSeconds)/60
                        Text(countdownTimerSeconds >= 10 ? "\(countdownTimerMinutes):\(countdownTimerSeconds)" : "\(countdownTimerMinutes):0\(countdownTimerSeconds)")
                            .padding()
                            .onReceive(timer) { _ in
                                if countdownTimer > 0 && timerRunning {
                                    countdownTimer -= 1
                                } else {
                                    timerRunning = false
                                }
                                
                            }
                            .font(.system(size: 40, weight: .bold))
                        HStack(spacing:30) {
                            Button("Start") {
                                timerRunning = true
                            }
                            Button("Reset") {
                                countdownTimer = 120
                                timerRunning = false
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)                  .clipShape(RoundedRectangle(cornerRadius: 16))                     .foregroundStyle(.pink)
                    .opacity(0.8)
                    Text("    ")
                    VStack {
                        AsyncImage(url: samplePlaylist.imageUrl) { phase in
                            if let image = phase.image {
                                image
                                    .resizable()
                                    .scaledToFill()
                            } else if phase.error != nil {
                                // Fallback if the URL fails
                                Image(systemName: "music.note.list")
                                    .font(.system(size: 32))
                            } else {
                                // Placeholder while loading
                                ProgressView()
                            }
                        }
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                        .padding(.top)
                        
                        Text(samplePlaylist.name)
                            .font(.headline)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 8)
                        
                        Text("\(samplePlaylist.totalTracks) Tracks")
                            .font(.caption)
                            .padding(.bottom)
                    }
                    .padding(5)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.pink)
                    .opacity(0.8)
                }
                //Reset Button
                HStack {
                    Button {
                        chosen.removeAll()
                    } label: {
                        Image(systemName: "clear.fill")
                    }
                    Text("Ready to leave?")
                }
                .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))                     .foregroundStyle(.pink)
                .opacity(0.8)
                .padding()
            }
        }
        .navigationTitle("Exercise!")
    }
}

#Preview {
    @Previewable @State var chosen: [String] = ["squat", "stretch"]
    @Previewable @State var numberOfSets: [Int] = [3, 2]
    @Previewable @State var numberCompleted: [Int] = [0, 0]
    WorkoutView(chosen: $chosen, numberOfSets: $numberOfSets, numberCompleted: $numberCompleted)
}
