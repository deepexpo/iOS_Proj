

import Foundation


struct FriendApiModalAdapter : ItemViewModalService{
    let apiService: FriendsAPI?
    let cache: FriendsCache?
    let select: (Friend) -> Void
    
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        apiService?.loadFriends {  result in
            DispatchQueue.mainAsyncIfNeeded {
                completion(result.map({ items in
                    cache?.save(items)
                    return items.map({ friends in
                        ItemViewModal(friends) {
                            select(friends)
                        }
                    })
                }))
            }
        }
    }
}

struct CardApiModalAdapter : ItemViewModalService{
    let apiService: CardAPI?
    let select: (Card) -> Void
    
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        apiService?.loadCards {  result in
            DispatchQueue.mainAsyncIfNeeded {
                completion(result.map({ cards in
                    cards.map({ card in
                        ItemViewModal(card) {
                            select(card)
                        }
                    })
                }))
            }
        }
    }
}

struct SentTransferApiModalAdapter : ItemViewModalService{
    let apiService: TransfersAPI?
    let select: (Transfer) -> Void
    
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        apiService?.loadTransfers { result in
            DispatchQueue.mainAsyncIfNeeded {
                completion(result.map({ transfers in
                    transfers.filter({ $0.isSender})
                        .map({ transfer in
                        ItemViewModal(transfer,longDateStyle: true) {
                            select(transfer)
                        }
                    })
                }))
            }
        }
    }
}

struct ReceivedTransferApiModalAdapter : ItemViewModalService{
    let apiService: TransfersAPI?
    let select: (Transfer) -> Void
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        apiService?.loadTransfers { result in
            DispatchQueue.mainAsyncIfNeeded {
                completion(result.map({ transfers in
                    transfers.filter({ !$0.isSender})
                        .map({ transfer in
                            ItemViewModal(transfer,longDateStyle: false) {
                            select(transfer)
                        }
                    })
                }))
            }
        }
    }
}

struct FriendCacheAdaptor : ItemViewModalService {
    let cache : FriendsCache?
    let select: (Friend) -> Void
    
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        cache?.loadFriends { result in
            DispatchQueue.mainAsyncIfNeeded {
                completion(result.map({ items in
                    return items.map({ item in
                        ItemViewModal(item) {
                            select(item)
                        }
                    })
                }))
            }
        }
    }
    
    
}

struct ItemServiceFallback : ItemViewModalService {
    let primaryService : ItemViewModalService
    let fallbackService : ItemViewModalService
    
    func loadItems(completion: @escaping (Result<[ItemViewModal], any Error>) -> Void) {
        primaryService.loadItems(completion: { primaryResult in
            switch primaryResult {
            case .success:
                completion(primaryResult)
            case .failure:
                fallbackService.loadItems(completion: completion)
            }
        })
        }
    }

class NullCache : FriendsCache {
    override func save(_ newFriends: [Friend]) {
        // do nothing
    }
}

extension ItemViewModalService {
    func fallBackTo(_ other: ItemViewModalService) -> ItemServiceFallback {
        ItemServiceFallback(primaryService: self, fallbackService: other)
    }
    
    func retry(_ retryCount :UInt)-> ItemViewModalService
    {
        var service : ItemViewModalService = self
        for _ in 0..<retryCount {
            service = service.fallBackTo(self)
        }
        return service
    }
}
