//
//  GlassesAPI.swift
//  GlassesFinder
//

import Alamofire
import CryptoKit
import Foundation
import Kingfisher
import UIKit

/// Networking, image loading and hashing helpers for the glasses catalog.
/// Alamofire and Kingfisher come from Swift Package Manager; CryptoKit ships with iOS.
enum GlassesAPI {

	/// Hex SHA-256 of the data, used to tell whether a downloaded catalog changed.
	static func fingerprint(of data: Data) -> String {
		SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
	}

	/// Downloads the catalog and passes back its bytes, or the request error.
	static func fetchCatalog(from url: URL, completion: @escaping (Result<Data, AFError>) -> Void) {
		AF.request(url).validate().responseData { response in
			completion(response.result)
		}
	}

	/// Loads a product image into the view, cached in memory and on disk by Kingfisher.
	static func loadImage(from url: URL, into imageView: UIImageView) {
		imageView.kf.setImage(with: url)
	}
}
