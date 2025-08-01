//
//  HomeViewController.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//
import UIKit
import Firebase
import FirebaseAI

class ViewController: UIViewController {

    // MARK: - UI Elements

    private lazy var homeButton: UIButton = createTabButton(image: UIImage(named: "home")!, isSelected: true)
        private lazy var searchButton: UIButton = createTabButton(image: UIImage(named: "search")!)

    private lazy var containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Properties

    private let homeVC = HomeViewController()
    private let searchVC = SearchViewController()
    private var currentViewController: UIViewController?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        // Setup Firebase
        FirebaseApp.configure()

        // Setup the tab bar and view container
        setupViews()

        // Check for user data and present the popup if needed
        checkAndPresentPopUp()
    }

    // MARK: - Tab Bar and View Management

    private func createTabButton(image: UIImage, isSelected: Bool = false) -> UIButton {
           let button = UIButton(type: .system)
           button.setImage(image, for: .normal)
           button.tintColor = isSelected ? .white : .systemGray
           button.translatesAutoresizingMaskIntoConstraints = false
           return button
       }

    private func setupViews() {
        let tabBarStackView = UIStackView(arrangedSubviews: [homeButton, searchButton])
        tabBarStackView.axis = .horizontal
        tabBarStackView.spacing = 40
        tabBarStackView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(tabBarStackView)
        view.addSubview(containerView)

        NSLayoutConstraint.activate([
            tabBarStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            tabBarStackView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 60),

            containerView.topAnchor.constraint(equalTo: tabBarStackView.bottomAnchor, constant: 20),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        homeButton.addTarget(self, action: #selector(didSelectHome), for: .primaryActionTriggered)
        searchButton.addTarget(self, action: #selector(didSelectSearch), for: .primaryActionTriggered)

        // Initially show the Home view controller
        show(viewController: homeVC)
    }

    private func show(viewController: UIViewController) {
        if let existingVC = currentViewController {
            existingVC.willMove(toParent: nil)
            existingVC.view.removeFromSuperview()
            existingVC.removeFromParent()
        }

        addChild(viewController)
        viewController.view.frame = containerView.bounds
        containerView.addSubview(viewController.view)
        viewController.didMove(toParent: self)

        currentViewController = viewController
    }

    @objc private func didSelectHome() {
        show(viewController: homeVC)
        homeButton.setTitleColor(.white, for: .normal)
        homeButton.titleLabel?.font = .systemFont(ofSize: 32, weight: .bold)
        searchButton.setTitleColor(.systemGray, for: .normal)
        searchButton.titleLabel?.font = .systemFont(ofSize: 32, weight: .regular)
    }

    @objc private func didSelectSearch() {
        show(viewController: searchVC)
        searchButton.setTitleColor(.white, for: .normal)
        searchButton.titleLabel?.font = .systemFont(ofSize: 32, weight: .bold)
        homeButton.setTitleColor(.systemGray, for: .normal)
        homeButton.titleLabel?.font = .systemFont(ofSize: 32, weight: .regular)
    }

    // MARK: - User Data Management

    private func hasUserData() -> Bool {
        return UserDefaults.standard.data(forKey: "userData") != nil
    }

    private func getUserData() -> User? {
        guard let data = UserDefaults.standard.data(forKey: "userData") else {
            return nil
        }
        return try? JSONDecoder().decode(User.self, from: data)
    }

    private func checkAndPresentPopUp() {
        if !hasUserData() {
            let popupVC = PopUpViewController()
            popupVC.modalPresentationStyle = .overFullScreen
            popupVC.onDataSubmitted = { [weak self] user in
                if let encoded = try? JSONEncoder().encode(user) {
                    UserDefaults.standard.set(encoded, forKey: "userData")
                }

                self?.dismiss(animated: true) {
                    Task {
                        await self?.homeVC.fetchRecommendations(for: user)
                    }
                }
            }
            present(popupVC, animated: true, completion: nil)
        } else {
            if let user = getUserData() {
                Task {
                    await homeVC.fetchRecommendations(for: user)
                }
            }
        }
    }
}
