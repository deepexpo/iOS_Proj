

import Foundation

struct User {
	static var shared: User?
	
	let id: UUID
	let name: String
	let isPremium: Bool
}
