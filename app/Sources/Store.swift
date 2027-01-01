import AtlasCore
import Observation
import StoreKit

@MainActor
@Observable
final class Store {
    private(set) var products: [String: Product] = [:]
    private(set) var owned: Set<String> = []
    var message: String?
    /// The product being bought right now, so its button can show progress.
    private(set) var purchasing: String?
    /// Goes up only when a purchase is verified, to drive the success haptic.
    private(set) var successCount = 0

    var unlocked: Bool { Shot.unlockAll || owned.contains(where: ProductID.grantsUnlock) }
    var isSupporter: Bool { owned.contains(ProductID.ward) || owned.contains(ProductID.stake) }

    private var updates: Task<Void, Never>?
    private var promotions: Task<Void, Never>?

    func start() async {
        if updates == nil {
            updates = Task { [weak self] in
                for await result in Transaction.updates { await self?.handle(result) }
            }
        }
        listenForStorePromotions()
        await refreshOwned()
        await loadProducts()
    }

    /// A purchase tapped on the App Store page itself arrives here and continues in the app.
    private func listenForStorePromotions() {
        guard promotions == nil else { return }
        promotions = Task { [weak self] in
            for await intent in PurchaseIntent.intents {
                await self?.buy(intent.product.id)
            }
        }
    }

    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: ProductID.all)
            products = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        } catch {
            // Shown only if a purchase is then attempted.
        }
    }

    func price(_ id: String) -> String? {
        #if DEBUG
        // The simulator has no store, so review screenshots show the prices set in App Store Connect.
        if Shot.name == "paywall" || Shot.name == "tipjar" {
            return [ProductID.unlock: "$4.99", ProductID.casserole: "$4.99",
                    ProductID.ward: "$99.99", ProductID.stake: "$499.99"][id]
        }
        #endif
        return products[id]?.displayPrice
    }

    func buy(_ id: String, quantity: Int = 1) async {
        guard purchasing == nil else { return }
        purchasing = id
        defer { purchasing = nil }
        if products[id] == nil { await loadProducts() }
        guard let product = products[id] else {
            message = String(localized: "This item is not available right now.")
            return
        }
        do {
            let options: Set<Product.PurchaseOption> = quantity > 1 ? [.quantity(quantity)] : []
            switch try await product.purchase(options: options) {
            case .success(let result):
                guard case .verified = result else {
                    message = String(localized: "The App Store could not confirm the purchase.")
                    break
                }
                await handle(result)
                successCount += 1
            case .pending:
                message = String(localized: "Your purchase is waiting for approval.")
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            message = String(localized: "The purchase did not go through.")
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshOwned()
            message = unlocked ? String(localized: "Purchases restored.") : String(localized: "No earlier purchase was found.")
        } catch {
            message = String(localized: "Restore did not finish.")
        }
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        await transaction.finish()
        await refreshOwned()
    }

    func refreshOwned() async {
        var current: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                current.insert(transaction.productID)
            }
        }
        owned = current
    }
}
