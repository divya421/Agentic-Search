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

    func configure(with recommendation: Recommendation) {
        titleLabel.text = recommendation.title
        genreLabel.text = recommendation.genre
        descriptionLabel.text = recommendation.explanation

        // Clear any existing platform labels
        platformsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }

        // Add a label for each platform
        for platform in recommendation.platforms {
            let platformLabel = UILabel()
            platformLabel.text = platform
            platformLabel.font = .systemFont(ofSize: 14, weight: .semibold)
            platformLabel.textColor = .white
            platformLabel.backgroundColor = .systemBlue
            platformLabel.layer.cornerRadius = 5
            platformLabel.layer.masksToBounds = true
            platformLabel.contentMode = .center
            platformLabel.textAlignment = .center
            platformLabel.setContentHuggingPriority(.required, for: .horizontal)
            platformsStackView.addArrangedSubview(platformLabel)
        }
    }
}
