//
//  DogViewModelTests.swift
//  DogLikeTests
//
//  Created by Dominik Baki on 07.04.25.
//

@testable import DogLike
import Testing

@MainActor
struct DogViewModelTests {
    
    @Test("Greetings function returns correct greeting") func testGreetingWithName() throws {
        
        let viewModel = DogViewModel()
        let testName = "Angelica"
        let expectedOutput = "Welcome to DogLike, Angelica!"
        
        let actualOutput = viewModel.greeting(name: testName)
        
        #expect(actualOutput == expectedOutput, "Die Begrüßung wurde nicht korrekt formatiert.")
    }
}
