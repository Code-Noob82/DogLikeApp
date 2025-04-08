//
//  MockDogRepository.swift
//  DogLikeTests
//
//  Created by Dominik Baki on 07.04.25.
//
import Foundation
@testable import DogLike

class MockDogRepository: DogRepositoryProtocol {
    
    private var results: [Result<URL, Error>]
    private var callIndex = 0
    
    init(results: [Result<URL, Error>]) {
        self.results = results
    }
    
    func fetchRandomDogImage() async throws -> URL {
        try await Task.sleep(for: .milliseconds(50))
        
        guard  callIndex < results.count else {
            enum MockError: Error { case outOfResults }
            print("Mock Error: No more results configured!")
            throw MockError.outOfResults
        }
        
        let result = results[callIndex]
        callIndex += 1
        
        print("Mock returning result at index \(callIndex - 1)")
        
        switch result {
        case .success(let url):
            return url
        case .failure(let error):
            throw error
        }
    }
}
