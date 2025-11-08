//
//  MockNetworkService.swift
//  WellnessAppTests
//
//  Created by Fernando Zaldivar on 6/11/25.
//

import Foundation
@testable import WellnessApp

final class MockNetworkService: NetworkServiceProtocol {
    
    var shouldFail = false
    var errorToThrow: NetworkError = .serverError(500)
    
    private lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        decoder.dateDecodingStrategy = .formatted(dateFormatter)
        return decoder
    }()
    
    func fetchSessions() async throws -> [WellnessSession] {
        if shouldFail {
            throw errorToThrow
        }
        
        return try loadMockSessions()
    }
    
    func fetchSession(id: String) async throws -> WellnessSession {
        if shouldFail {
            throw errorToThrow
        }
        
        let sessions = try loadMockSessions()
        
        guard let session = sessions.first(where: { $0.id == id }) else {
            throw NetworkError.noData
        }
        
        return session
    }
    
    private func loadMockSessions() throws -> [WellnessSession] {
        guard let url = Bundle(for: type(of: self)).url(forResource: "MockSessions", withExtension: "json") else {
            throw NetworkError.noData
        }
        
        let data = try Data(contentsOf: url)
        let sessions = try decoder.decode([WellnessSession].self, from: data)
        return sessions
    }
}
