//
//  ViewController.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//

import UIKit
import Firebase
import FirebaseAI

// A class to represent a single movie or TV show recommendation.
// This `Codable` struct mirrors the JSON structure we want the Gemini API to return.
struct Recommendation: Codable, Hashable {
    let title: String
    let genre: String
    let explanation: String
    // Added a new property to hold the streaming platform information.
    let platforms: [String]

    // Conforming to `Hashable` is required for `UICollectionViewDiffableDataSource`.
    func hash(into hasher: inout Hasher) {
        hasher.combine(title)
    }
}

struct Section: Codable, Hashable {
    // The 'id' is now optional to prevent decoding errors if the key is missing from the API response.
    let id: String?
    let title: String
    let recommendations: [Recommendation]

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(title)
    }
}

class ViewController: UIViewController {
    private let collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        collectionView.backgroundColor = .clear
        return collectionView
    }()

    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()

    private let errorLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .red
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()

    private var generativeModel: GenerativeModel?
    private var dataSource: UICollectionViewDiffableDataSource<Section, Recommendation>!
    private var recommendations: [Section] = []

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        presentPopUp()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        setupGenerativeModel()
        setupCollectionView()
        setupViews()
        setupDataSource()
    }

    private func setupGenerativeModel() {
        FirebaseApp.configure()
        let generationConfig = GenerationConfig(
            responseMIMEType: "application/json",
                    responseSchema: {
                        Schema.array(items: .object(properties: [
                            "id": .string(description: "A unique identifier for the section."),
                            "title": .string(description: "The title of the content rail, like 'Trending Now'."),
                            "recommendations": .array(items: .object(properties: [
                                "title": .string(description: "The title of the movie or TV show."),
                                "genre": .string(description: "The primary genre of the content."),
                                "explanation": .string(description: "A short, engaging explanation of why the user might like this content."),
                                // Added a new property for streaming platforms.
                                "platforms": .array(items: .string(description: "A list of streaming platforms where the content is available, e.g., 'Netflix', 'Disney+', 'Max'."))
                            ]))
                        ]))
                    }()
                )
        self.generativeModel = FirebaseAI.firebaseAI(backend: .googleAI()).generativeModel(
            modelName: "gemini-2.5-flash-preview-05-20",
            generationConfig: generationConfig // This is where the configuration should be passed
        )
    }

    private func setupViews() {
        view.addSubview(collectionView)
        view.addSubview(activityIndicator)
        view.addSubview(errorLabel)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            errorLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            errorLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }

    private func setupCollectionView() {
        collectionView.collectionViewLayout = createLayout()
        collectionView.register(RecommendationCell.self, forCellWithReuseIdentifier: RecommendationCell.reuseIdentifier)
        collectionView.register(
            UICollectionViewCell.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: "Header"
        )
    }

    private func setupDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Section, Recommendation>(collectionView: collectionView) {
            (collectionView, indexPath, recommendation) -> UICollectionViewCell? in

            guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RecommendationCell.reuseIdentifier, for: indexPath) as? RecommendationCell else {
                return nil
            }
            cell.configure(with: recommendation)
            return cell
        }

        // Setup the supplementary view for the section headers
        dataSource.supplementaryViewProvider = { [weak self] (collectionView, kind, indexPath) -> UICollectionReusableView? in
            guard let self = self, kind == UICollectionView.elementKindSectionHeader else {
                return nil
            }

            // Create a basic view for the header
            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "Header", for: indexPath)
            header.subviews.forEach({ $0.removeFromSuperview() }) // Clear existing subviews

            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.textColor = .white
            label.font = .systemFont(ofSize: 36, weight: .bold)
            label.text = self.recommendations[indexPath.section].title

            header.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
                label.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -20),
                label.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -10)
            ])
            return header
        }
    }

    private func createLayout() -> UICollectionViewLayout {
        // Create a horizontal rail for each section
        let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(widthDimension: .absolute(300), heightDimension: .absolute(400))
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])

        let section = NSCollectionLayoutSection(group: group)
        section.orthogonalScrollingBehavior = .continuous
        section.interGroupSpacing = 20
        section.contentInsets = NSDirectionalEdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20)

        // Add a header to each section
        let headerSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .estimated(70))
        let header = NSCollectionLayoutBoundarySupplementaryItem(
            layoutSize: headerSize,
            elementKind: UICollectionView.elementKindSectionHeader,
            alignment: .top
        )
        section.boundarySupplementaryItems = [header]

        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateUIWithRecommendations() {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Recommendation>()
        snapshot.appendSections(recommendations)
        for section in recommendations {
            snapshot.appendItems(section.recommendations, toSection: section)
        }
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    private func hasUserData() -> Bool {
        return UserDefaults.standard.data(forKey: "userData") != nil
    }

    private func getUserData() -> User? {
        guard let data = UserDefaults.standard.data(forKey: "userData") else {
            return nil
        }
        return try? JSONDecoder().decode(User.self, from: data)
    }


    func fetchRecommendations(for user: User) async {
            // Update UI for loading state.
            DispatchQueue.main.async {
                self.activityIndicator.startAnimating()
                self.errorLabel.text = nil
                self.recommendations = []
                self.updateUIWithRecommendations()
            }

        let generationConfig = GenerationConfig(
            responseMIMEType: "application/json",
            responseSchema: {
                Schema.array(items: .object(properties: [
                    "id": .string(description: "A unique identifier for the section."),
                    "title": .string(description: "The title of the content rail, like 'Trending Now'."),
                    "recommendations": .array(items: .object(properties: [
                        "title": .string(description: "The title of the movie or TV show."),
                        "genre": .string(description: "The primary genre of the content."),
                        "explanation": .string(description: "A short, engaging explanation of why the user might like this content."),
                        // Added a new property for streaming platforms.
                        "platforms": .array(items: .string(description: "A list of streaming platforms where the content is available, e.g., 'Netflix', 'Disney+', 'Max'."))
                    ]))
                ]))
            }()
        )

        let prompt = """
                You are a TV and movie recommendation expert. Based on the following user data, provide 3 distinct sets of content recommendations for different categories: "Trending Now in Area", "Most Watched According to age", and "Sugestion base on genre interest". The recommendations should be formatted as a JSON array of objects.

                User Data:
                - Age: \(user.age)
                - Location: \(user.location)
                - Preferred Genres: \(user.interests.joined(separator: ", "))

                Constraints:
                - Each of the three objects in the top-level array must have an 'id' and 'title'.
                - The 'title' must be one of the following: "Trending Now", "Most Watched", or "Based on your interest".
                - Each object must contain a 'recommendations' array with at least 10 items.
                - Each item in the 'recommendations' array must have 'title', 'genre', and 'explanation' keys.
                - Additionally, each item must have a "platforms" key which is a string array of streaming services where the content is available (e.g., ["Netflix", "Disney+", "Max"]).
                - The recommendations must be suitable for the user's age and location.
                - The output must be a single JSON array, with no other text or formatting.
                """
            do {
                let response = try await generativeModel?.generateContent(prompt)

                if let text = response?.text, let data = text.data(using: .utf8) {
                    let decodedRecommendations = try JSONDecoder().decode([Section].self, from: data)
                    self.recommendations = decodedRecommendations
                    DispatchQueue.main.async {
                        self.updateUIWithRecommendations()
                    }
                    print("@@@ recommendation", recommendations)
                } else {
                    DispatchQueue.main.async {
                        self.errorLabel.text = "Could not get valid recommendations from the API."
                    }
                }
            } catch {
                print("Error fetching recommendations: \(error)")
                DispatchQueue.main.async {
                    self.errorLabel.text = "An error occurred: \(error.localizedDescription)"
                }
            }

        DispatchQueue.main.async {
            self.activityIndicator.stopAnimating()
        }

            // Update UI for end of loading state.
        }

    private func presentPopUp() {
            let popupVC = PopUpViewController()
            popupVC.modalPresentationStyle = .overFullScreen
            popupVC.onDataSubmitted = { [weak self] user in
                // Save the user data to UserDefaults
                if let encoded = try? JSONEncoder().encode(user) {
                    UserDefaults.standard.set(encoded, forKey: "userData")
                }
                if let user = self?.getUserData() {
                    print("### user", user)
                } else {
                    print("### user nil", user)
                }

                // Dismiss the popup and fetch recommendations
                self?.dismiss(animated: true) {
                    Task {
                        await self?.fetchRecommendations(for: user)
                    }
                }
            }
            present(popupVC, animated: true, completion: nil)
        }

}



