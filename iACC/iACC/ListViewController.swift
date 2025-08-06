

import UIKit

protocol ItemViewModalService {
    func loadItems(completion: @escaping (Result<[ItemViewModal], Error>) -> Void)
}

class ListViewController: UITableViewController {
	var items = [ItemViewModal]()
    
    var service : ItemViewModalService?
    //var cacheService :ItemViewModalService?
	
	var retryCount = 0
	var maxRetryCount = 0
	var shouldRetry = false
	
	var longDateStyle = false
	
	var fromReceivedTransfersScreen = false
	var fromSentTransfersScreen = false
	var fromCardsScreen = false
	var fromFriendsScreen = false
	
	override func viewDidLoad() {
		super.viewDidLoad()
		
		refreshControl = UIRefreshControl()
		refreshControl?.addTarget(self, action: #selector(refresh), for: .valueChanged)
	}
	
	override func viewDidAppear(_ animated: Bool) {
		super.viewDidAppear(animated)
		
		if tableView.numberOfRows(inSection: 0) == 0 {
			refresh()
		}
	}
	
	@objc private func refresh() {
		refreshControl?.beginRefreshing()
        service?.loadItems(completion: handleAPIResult(_:))
	}
	
    private func handleAPIResult(_ result: Result<[ItemViewModal], Error>) {
		switch result {
		case let .success(items):
            self.items = items
			self.retryCount = 0
			self.refreshControl?.endRefreshing()
			self.tableView.reloadData()
			
		case let .failure(error):
				let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
				alert.addAction(UIAlertAction(title: "Ok", style: .default))
				self.presenterVC.present(alert, animated: true)
				self.refreshControl?.endRefreshing()
		}
	}
	
	override func numberOfSections(in tableView: UITableView) -> Int {
		1
	}
	
	override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
		items.count
	}
	
	override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
		let item = items[indexPath.row]
		let cell = tableView.dequeueReusableCell(withIdentifier: "ItemCell") ?? UITableViewCell(style: .subtitle, reuseIdentifier: "ItemCell")
		cell.configure(item)
		return cell
	}
	
	override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
		let item = items[indexPath.row]
        item.select()
	}
    
    func selectFriend(_ friend:Friend){
        let vc = FriendDetailsViewController()
        vc.friend = friend
        self.show(vc, sender: self)
    }
    
    func selectCard(_ card:Card){
        let vc = CardDetailsViewController()
        vc.card = card
        self.show(vc, sender: self)
    }
    func selectTransfer(_ transfer:Transfer){
        let vc = TransferDetailsViewController()
        vc.transfer = transfer
        self.show(vc, sender: self)
    }
	
	@objc func addCard() {
        self.show(AddCardViewController(), sender: self)
	}
	
	@objc func addFriend() {
        self.show(AddFriendViewController(), sender: self)
	}
	
	@objc func sendMoney() {
        self.show(SendMoneyViewController(), sender: self)
	}
	
	@objc func requestMoney() {
        self.show(RequestMoneyViewController(), sender: self)
	}
}

struct ItemViewModal {
    let title: String
    let subtitle: String
    var select: () -> Void
    
     init(_ item: Any, longDateStyle: Bool, select : @escaping () -> Void) {
        if let friend = item as? Friend {
            self.init(friend, select: select)
        } else if let card = item as? Card {
            self.init(card, select: select)
        } else if let transfer = item as? Transfer {
              self.init(transfer, longDateStyle: false, select: select)
        } else {
            fatalError("unknown item: \(item)")
        }
    }
    
   
    
   
   
}

extension ItemViewModal {
    init(_ friend :Friend, select : @escaping () -> Void){
        self.title = friend.name
        self.subtitle = friend.phone
        self.select = select
    }
}
extension ItemViewModal {
    init(_ card : Card, select : @escaping () -> Void){
        self.title = card.number
        self.subtitle = card.holder
        self.select = select
    }
}
extension ItemViewModal {
    
    init (_ transfer : Transfer, longDateStyle: Bool, select : @escaping () -> Void){
        let numberFormatter = Formatters.number
        numberFormatter.numberStyle = .currency
        numberFormatter.currencyCode = transfer.currencyCode
        
        let amount = numberFormatter.string(from: transfer.amount as NSNumber)!
        self.title = "\(amount) • \(transfer.description)"
        
        let dateFormatter = Formatters.date
        if longDateStyle {
            dateFormatter.dateStyle = .long
            dateFormatter.timeStyle = .short
            self.subtitle = "Sent to: \(transfer.recipient) on \(dateFormatter.string(from: transfer.date))"
        } else {
            dateFormatter.dateStyle = .short
            dateFormatter.timeStyle = .short
            self.subtitle = "Received from: \(transfer.sender) on \(dateFormatter.string(from: transfer.date))"
        }
        self.select = select
    }
}

extension UITableViewCell {
    func configure(_ item: ItemViewModal) {
        textLabel?.text = item.title
        detailTextLabel?.text = item.subtitle
	}
}
