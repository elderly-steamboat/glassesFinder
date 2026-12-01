//
//  GlassesAPITests.swift
//  GlassesFinderTests
//

import Foundation
import Testing
@testable import GlassesFinder

struct GlassesAPITests {

	@Test func fingerprintIsHexSHA256() {
		// Known SHA-256 of "abc" (FIPS 180-2 test vector)
		let hash = GlassesAPI.fingerprint(of: Data("abc".utf8))
		#expect(hash == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
	}
}
