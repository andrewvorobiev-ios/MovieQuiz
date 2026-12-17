import XCTest
@testable import MovieQuiz

struct StubNetworkClient: NetworkClientProtocol {
    enum TestError: Error {
        case test
    }

    let emulateError: Bool

    func fetch(url: URL, handler: @escaping (Result<Data, Error>) -> Void) {
        if emulateError {
            handler(.failure(TestError.test))
        } else {
            handler(.success(expectedResponse))
        }
    }

    private var expectedResponse: Data {
                """
                {
                    "errorMessage": "",
                    "items": [
                        {
                            "fullTitle": "Prey (2022)",
                            "imDbRating": 7.2,
                            "image": "https://example.com/prey.jpg"
                        },
                        {
                            "fullTitle": "The Gray Man (2022)",
                            "imDbRating": 6.5,
                            "image": "https://example.com/gray-man.jpg"
                        }
                    ]
                }
                """.data(using: .utf8) ?? Data()
    }
}


final class MoviesLoaderTests: XCTestCase {

    func testSuccessLoading() throws {
        // Given
        let stubNetworkClient = StubNetworkClient(emulateError: false)
        let loader = MoviesLoader(networkClient: stubNetworkClient)
        // When
        let expectation = expectation(description: "Loading expectation")
        loader.loadMovies { result in


            // Then
            switch result {
            case .success(let movies):
                XCTAssertEqual(movies.items.count, 2)
                expectation.fulfill()

            case .failure(_):
                XCTFail("Unexpected failure")
            }
        }
        waitForExpectations(timeout: 1)
    }

    func testFailureLoading() throws {
        // Given
        let stubNetworkClient = StubNetworkClient(emulateError: true)
        let loader = MoviesLoader(networkClient: stubNetworkClient)

        // When
        let expectation = expectation(description: "Loading expectation")

        loader.loadMovies{ result in

            // Then
            switch result {
            case .success(_):
                XCTFail("Unexpected success")

            case .failure(_):
                expectation.fulfill()
            }
        }
        waitForExpectations(timeout: 1)
    }
}
