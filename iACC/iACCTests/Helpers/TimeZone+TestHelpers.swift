

import Foundation

extension TimeZone {
	static var GMT: TimeZone {
		TimeZone(secondsFromGMT: 0)!
	}
}
