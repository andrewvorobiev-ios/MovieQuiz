import Foundation

struct MoviesLoader: MoviesLoaderProtocol {

    // MARK: - Private Properties
    private let networkClient: NetworkClientProtocol

    private var mostPopularMoviesUrl: URL {
        guard let url = URL(string: "https://tv-api.com/api/top-250-movies?apikey=juv0ohccyeycmvbwn4du") else {
            preconditionFailure("Unable to construct mostPopularMoviesUrl")
        }
        return url
    }

    // MARK: - Initialization

    init(networkClient: NetworkClientProtocol = NetworkClient()) {
        self.networkClient = networkClient
    }


    // MARK: - Public Methods

    func loadMovies(handler: @escaping (Result<MostPopularMovies, Error>) -> Void) {
        networkClient.fetch(url: mostPopularMoviesUrl) { result in
            switch result {
            case .success(let data):
                do {
                    let mostPopularMovies = try JSONDecoder().decode(MostPopularMovies.self, from: data)
                    handler(.success(mostPopularMovies))
                } catch {
                    handler(.failure(error))
                }
            case .failure(let error):
                handler(.failure(error))
            }
        }
    }
}
