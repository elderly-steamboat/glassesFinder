//
//  ViewController.swift
//  GlassesFinder
//
//  Created by Ibrahim Hassan on 29/11/26.
//

import UIKit

class ViewController: UIViewController {

	override func viewDidLoad() {
		super.viewDidLoad()
		let titleLabel = UILabel()
		titleLabel.text = "Find My Glasses"
		titleLabel.font = .preferredFont(forTextStyle: .largeTitle)
		titleLabel.adjustsFontForContentSizeCategory = true
		titleLabel.accessibilityIdentifier = "mainTitleLabel"
		titleLabel.translatesAutoresizingMaskIntoConstraints = false
		view.addSubview(titleLabel)
		NSLayoutConstraint.activate([
			titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
			titleLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
		])
	}


}

