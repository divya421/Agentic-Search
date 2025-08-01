//
//  SearchViewController.swift
//  Agentic-Search
//
//  Created by Divya Panwar on 01/08/25.
//
import UIKit

class SearchViewController: UIViewController {

    private let label: UILabel = {
        let label = UILabel()
        label.text = "Search functionality coming soon."
        label.textColor = .white
        label.font = .systemFont(ofSize: 40)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}
