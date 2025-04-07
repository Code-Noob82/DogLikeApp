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
    
    @Test("Greetings function returns correct greeting")
    func testGreetingWithName() throws {
        
        let viewModel = DogViewModel()
        let testName = "Angelica"
        let expectedOutput = "Welcome to DogLike, Angelica!"
        
        let actualOutput = viewModel.greeting(name: testName)
        
        #expect(actualOutput == expectedOutput, "Die Begrüßung wurde nicht korrekt formatiert.")
    }
    // Test 1: Überprüft die Extraktion bei einer Standard-URL
    @Test("Extracts breed name from a valid standart URL")
    func testBreedNameValidURL() throws {
        
        let viewModel = DogViewModel()
        let testURL = "https://images.dog.ceo/breeds/pembroke/n02113023_2330.jpg"
        let expectedBreed = "pembroke"
        
        let actualBreed = viewModel.extractBreedName(from: testURL)
        
        #expect(actualBreed == expectedBreed, "Die Rasse konnte nicht korrekt aus der Standard-URL extrahiert werden.")
    }
    // Test 2: Überprüft das Verhalten, wenn der '/breeds/' Teil fehlt
    @Test("Returns nil when URL does not contain '/breeds/' part")
    func testExtractBreedNameMissingBreedsPart() throws {
        
        let viewModel = DogViewModel()
        let testURL = "https://images.dog.ceo/images/random_image.jpg"
        
        let actualBreed: String? = viewModel.extractBreedName(from: testURL)
        
        #expect(actualBreed == nil, "Sollte nil für einen leeren String zurückgeben, wenn '/breeds/' nicht vorhanden ist, hat aber \(actualBreed ?? "einen Wert") zurückgegeben.")
    }
    
    // Test 3: Überprüft das Verhalten bei einer leeren Eingabe
    @Test("Returns nil for an empty input string")
    func testExtractBreedNameEmptyInput() throws {
        
        let viewModel = DogViewModel()
        let testURL = ""
        
        let actualBreed = viewModel.extractBreedName(from: testURL)
        
        #expect(actualBreed == nil, "Sollte nil für einen leeren String zurückgeben.")
    }
    
    // Test 4: Überprüft das Verhalten, wenn nach '/breeds/' nichts kommt
    @Test("Returns nil when URL ends just after '/breeds/'")
    func testExtractBreedNameMissingRestOfURL() throws {
        
        let viewModel = DogViewModel()
        let testURL = "https://images.dog.ceo/breeds/"
        
        let actualBreed = viewModel.extractBreedName(from: testURL)
        
        #expect(actualBreed == nil, "Sollte nil zurückgeben, wenn die URL nach 'breeds' endet.")
    }
}
