//
//  Service.swift
//  GymGirlie
//
//  Created by Mia Sundman on 4/20/26.
//
import SwiftUI
import SpotifyiOS
import Foundation

class MusicService {
    private let baseURL = "https://api.spotify.com/v1"

    func getUserPlaylists(token: String) async throws -> [SpotifyPlaylist] {
        // 1. Point to the playlists endpoint
        guard let url = URL(string: "\(baseURL)/me/playlists") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            // Good debugging practice!
            print("Server Error Details: \(String(data: data, encoding: .utf8) ?? "Unknown error")")
            throw URLError(.badServerResponse)
        }

        // 2. Decode using the new playlist structure
        let decodedData = try JSONDecoder().decode(UserPlaylistsResponse.self, from: data)

        // 3. Map Spotify's network models into your clean UI model
        let playlists: [SpotifyPlaylist] = decodedData.items.map { item in
            SpotifyPlaylist(
                id: item.id,
                name: item.name,
                totalTracks: item.tracks.total,
                // Safely grab the first image URL if it exists
                imageUrl: item.images?.first.flatMap { URL(string: $0.url) }
            )
        }

        return playlists
    }
}
