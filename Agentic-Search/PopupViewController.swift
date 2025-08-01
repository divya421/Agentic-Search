//
//  PopupViewController.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//

import UIKit
import Foundation

class PopUpViewController: UIViewController {

    // Define a closure to be called when the user data is submitted.
    // This allows the presenting view controller to receive the data and dismiss the popup.
    var onDataSubmitted: ((User) -> Void)?

    // MARK: - UI Elements

    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(white: 0.1, alpha: 0.8)
        view.layer.cornerRadius = 20
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Tell us about yourself"
        label.font = .systemFont(ofSize: 40, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let nameField: UITextField = {
        let field = UITextField()
        field.placeholder = "Name"
        field.textColor = .white
        field.borderStyle = .roundedRect
        field.backgroundColor = UIColor(white: 0.3, alpha: 0.5)
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let ageField: UITextField = {
        let field = UITextField()
        field.placeholder = "Age"
        field.textColor = .white
        field.borderStyle = .roundedRect
        field.backgroundColor = UIColor(white: 0.3, alpha: 0.5)
        field.keyboardType = .numberPad
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let locationField: UITextField = {
        let field = UITextField()
        field.placeholder = "Location (e.g., 'London, UK')"
        field.textColor = .white
        field.borderStyle = .roundedRect
        field.backgroundColor = UIColor(white: 0.3, alpha: 0.5)
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let interestsLabel: UILabel = {
        let label = UILabel()
        label.text = "Select your interests:"
        label.font = .systemFont(ofSize: 24)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private lazy var genresStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .equalSpacing
        stackView.alignment = .leading
        stackView.spacing = 15
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

    private let submitButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Submit", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 28, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 12
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let genres = ["Sci-Fi", "Comedy", "Romantic", "Action", "Drama", "Fantasy"]
    private var selectedGenres: Set<String> = []

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupGenreCheckboxes()
    }

    // MARK: - UI Setup

    private func setupViews() {
        view.backgroundColor = UIColor(white: 0, alpha: 0.7) // Semi-transparent black background
        view.addSubview(containerView)

        let subviews = [titleLabel, nameField, ageField, locationField, interestsLabel, genresStackView, submitButton]
        subviews.forEach { containerView.addSubview($0) }

        // Setup constraints for the container view
        NSLayoutConstraint.activate([
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            containerView.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.6),
            containerView.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.7),
        ])

        // Setup constraints for subviews within the container
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 40),
            titleLabel.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),

            nameField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 30),
            nameField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 40),
            nameField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -40),
            nameField.heightAnchor.constraint(equalToConstant: 60),

            ageField.topAnchor.constraint(equalTo: nameField.bottomAnchor, constant: 20),
            ageField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            ageField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            ageField.heightAnchor.constraint(equalToConstant: 60),

            locationField.topAnchor.constraint(equalTo: ageField.bottomAnchor, constant: 20),
            locationField.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            locationField.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),
            locationField.heightAnchor.constraint(equalToConstant: 60),

            interestsLabel.topAnchor.constraint(equalTo: locationField.bottomAnchor, constant: 30),
            interestsLabel.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),

            genresStackView.topAnchor.constraint(equalTo: interestsLabel.bottomAnchor, constant: 20),
            genresStackView.leadingAnchor.constraint(equalTo: nameField.leadingAnchor),
            genresStackView.trailingAnchor.constraint(equalTo: nameField.trailingAnchor),

            submitButton.topAnchor.constraint(equalTo: genresStackView.bottomAnchor, constant: 40),
            submitButton.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            submitButton.widthAnchor.constraint(equalTo: nameField.widthAnchor, multiplier: 0.5),
            submitButton.heightAnchor.constraint(equalToConstant: 70)
        ])

        submitButton.addTarget(self, action: #selector(handleSubmit), for: .primaryActionTriggered)
    }

    private func setupGenreCheckboxes() {
        let firstRow = UIStackView()
        firstRow.axis = .horizontal
        firstRow.distribution = .fillEqually
        firstRow.spacing = 20

        let secondRow = UIStackView()
        secondRow.axis = .horizontal
        secondRow.distribution = .fillEqually
        secondRow.spacing = 20

        for (index, genre) in genres.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(genre, for: .normal)
            button.tag = index
            button.layer.borderWidth = 2
            button.layer.borderColor = UIColor.white.cgColor
            button.layer.cornerRadius = 10
            button.setTitleColor(.white, for: .normal)
            button.contentEdgeInsets = UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15)

            // The `for: .primaryActionTriggered` event is crucial for TVOS remote clicks
            button.addTarget(self, action: #selector(genreCheckboxTapped(_:)), for: .primaryActionTriggered)

            if index < genres.count / 2 {
                firstRow.addArrangedSubview(button)
            } else {
                secondRow.addArrangedSubview(button)
            }
        }

        genresStackView.addArrangedSubview(firstRow)
        genresStackView.addArrangedSubview(secondRow)

        NSLayoutConstraint.activate([
            firstRow.widthAnchor.constraint(equalTo: genresStackView.widthAnchor),
            secondRow.widthAnchor.constraint(equalTo: genresStackView.widthAnchor)
        ])
    }

    // MARK: - Actions

    @objc private func genreCheckboxTapped(_ sender: UIButton) {
        let genre = genres[sender.tag]
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
            sender.backgroundColor = .clear
        } else {
            selectedGenres.insert(genre)
            sender.backgroundColor = .systemBlue
        }
    }

    @objc private func handleSubmit() {
        guard let name = nameField.text, !name.isEmpty,
              let ageString = ageField.text, let age = Int(ageString),
              let location = locationField.text, !location.isEmpty,
              !selectedGenres.isEmpty
        else {
            // In a real app, you would show an error to the user
            print("Please fill in all fields and select at least one genre.")
            return
        }

        let user = User(name: name, age: age, location: location, interests: Array(selectedGenres))

        // Call the completion handler with the user data
        onDataSubmitted?(user)
    }
}
