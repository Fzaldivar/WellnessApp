//
//  NetworkService.swift
//  WellnessApp
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation

// MARK: - NetworkServiceProtocol

protocol NetworkServiceProtocol {
    func fetchSessions() async throws -> [WellnessSession]
    func fetchSession(id: String) async throws -> WellnessSession
}

// MARK: - NetworkService

final class NetworkService: NetworkServiceProtocol {
    
    private let baseURL: String
    private let session: URLSession
    
    private lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
        return decoder
    }()
    
    init(
        baseURL: String = "https://690cf94ba6d92d83e8501f08.mockapi.io/api/v1",
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }
    
    func fetchSessions() async throws -> [WellnessSession] {
        let endpoint = "\(baseURL)/sessions"
        
        guard let url = URL(string: endpoint) else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            try validateResponse(response)
            let sessions = try decoder.decode([WellnessSession].self, from: data)
            return sessions
        } catch let error as NetworkError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw NetworkError.decodingError(decodingError)
        } catch {
            throw NetworkError.unknown(error)
        }
    }
    
    func fetchSession(id: String) async throws -> WellnessSession {
        let endpoint = "\(baseURL)/sessions/\(id)"
        
        guard let url = URL(string: endpoint) else {
            throw NetworkError.invalidURL
        }
        
        do {
            let (data, response) = try await session.data(from: url)
            try validateResponse(response)
            let session = try decoder.decode(WellnessSession.self, from: data)
            return session
        } catch let error as NetworkError {
            throw error
        } catch let decodingError as DecodingError {
            print("❌ Decoding error: \(decodingError)")
            throw NetworkError.decodingError(decodingError)
        } catch {
            throw NetworkError.unknown(error)
        }
    }
}

// MARK: - Private Helpers

private extension NetworkService {
    func validateResponse(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            return
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
}
