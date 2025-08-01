//
//  RecommendationCell.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//

import UIKit

class RecommendationCell: UICollectionViewCell {

    static let reuseIdentifier = "RecommendationCell"

    private let imageView: UIView = {
        let view = UIView()
        view.backgroundColor = .darkGray
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let genreLabel: UILabel = {
        let label = UILabel()
        label.textColor = .darkGray
        label.font = .systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 18)
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let platformsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 10
        stackView.alignment = .leading
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private lazy var textStackView: UIStackView = {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, genreLabel, descriptionLabel, platformsStackView])
        stackView.axis = .vertical
        stackView.spacing = 5
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupViews() {
        // Set up the default appearance for the cell and its content view
        self.contentView.layer.cornerRadius = 10
        self.contentView.clipsToBounds = false
        self.layer.shadowColor = UIColor.black.cgColor
        self.layer.shadowRadius = 10
        self.layer.shadowOpacity = 0.0
        self.layer.shadowOffset = .zero

        contentView.addSubview(imageView)
        contentView.addSubview(textStackView)

        NSLayoutConstraint.activate([
            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalTo: contentView.heightAnchor, multiplier: 0.7),

            textStackView.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10),
            textStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            textStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
        ])
    }

    /// Creates and returns a styled button for a streaming platform using an image.
    private func createPlatformImageButton(imageName: String) -> UIButton? {
        // Attempt to create a button with the image from the asset catalog.
        if let image = UIImage(named: imageName) {
            let button = UIButton(type: .system)
            button.setImage(image, for: .normal)
            button.tintColor = .white
            button.backgroundColor = .magenta // Use magenta color
            button.layer.cornerRadius = 15 // A fixed size for a small circular button
            button.widthAnchor.constraint(equalToConstant: 30).isActive = true
            button.heightAnchor.constraint(equalToConstant: 30).isActive = true
            return button
        }
        // If the image is not found, return nil.
        return nil
    }

    /// Creates and returns a styled button for a streaming platform using a text title as a fallback.
    private func createPlatformTextButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title.prefix(1).uppercased(), for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .magenta // Use magenta color
        button.layer.cornerRadius = 15 // A fixed size for a small circular button
        button.widthAnchor.constraint(equalToConstant: 30).isActive = true
        button.heightAnchor.constraint(equalToConstant: 30).isActive = true
        return button
    }

    /// Creates a button to represent remaining platforms.
    private func createMoreButton(remainingCount: Int) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle("+\(remainingCount) more", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .magenta // Use magenta color
        button.layer.cornerRadius = 15
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 5, bottom: 0, right: 5)
        return button
    }

    func configure(with recommendation: Recommendation) {
        titleLabel.text = recommendation.title
        genreLabel.text = recommendation.genre
        descriptionLabel.text = recommendation.explanation
        print("@@@ configure", recommendation.platforms)

        // Clear any existing platform views
        platformsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // Display a maximum of two platform buttons
        let maxPlatformsToShow = 2

        // Add a button for each primary platform
        for (index, platform) in recommendation.platforms.enumerated() {
            if index < maxPlatformsToShow {
                // First, try to create a button with an image.
                if let platformButton = createPlatformImageButton(imageName: platform) {
                    platformsStackView.addArrangedSubview(platformButton)
                } else {
                    // If no image is found, fall back to a text button.
                    let platformButton = createPlatformTextButton(title: platform)
                    platformsStackView.addArrangedSubview(platformButton)
                }
            } else {
                break
            }
        }

        // If there are more than two platforms, add a "+N more" button
        if recommendation.platforms.count > maxPlatformsToShow {
            let remainingCount = recommendation.platforms.count - maxPlatformsToShow
            let moreButton = createMoreButton(remainingCount: remainingCount)
            platformsStackView.addArrangedSubview(moreButton)
        }
    }

    // Add focus animation and effect
    override func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {
        super.didUpdateFocus(in: context, with: coordinator)

        // Define the focus state animations
        if context.nextFocusedView == self {
            coordinator.addCoordinatedAnimations({
                self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                self.layer.shadowOpacity = 0.5
            }, completion: nil)
        } else if context.previouslyFocusedView == self {
            coordinator.addCoordinatedAnimations({
                self.transform = .identity
                self.layer.shadowOpacity = 0.0
            }, completion: nil)
        }
    }
}
