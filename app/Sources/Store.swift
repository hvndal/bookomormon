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

    func start() async {
        if updates == nil {
            updates = Task { [weak self] in
                for await result in Transaction.updates { await self?.handle(result) }
            }
        }
        await refreshOwned()
        await loadProducts()
    }

    func loadProducts() async {
        do {
            let loaded = try await Product.products(for: ProductID.all)
            products = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        } catch {
            // Shown only if a purchase is then attempted.
        }
    }

    func price(_ id: String) -> String? { products[id]?.displayPrice }

    func buy(_ id: String, quantity: Int = 1) async {
        guard purchasing == nil else { return }
        purchasing = id
        defer { purchasing = nil }
        if products[id] == nil { await loadProducts() }
        guard let product = products[id] else {
            message = "This item is not available right now."
            return
        }
        do {
            let options: Set<Product.PurchaseOption> = quantity > 1 ? [.quantity(quantity)] : []
            switch try await product.purchase(options: options) {
            case .success(let result):
                guard case .verified = result else {
                    message = "The App Store could not confirm the purchase."
                    break
                }
                await handle(result)
                successCount += 1
            case .pending:
                message = "Your purchase is waiting for approval."
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            message = "The purchase did not go through."
        }
    }

    func restore() async {
        do {
            try await AppStore.sync()
            await refreshOwned()
            message = unlocked ? "Purchases restored." : "No earlier purchase was found."
        } catch {
            message = "Restore did not finish."
        }
    }

    private func handle(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }
        await transaction.finish()
        await refreshOwned()
    }

    private func refreshOwned() async {
        var current: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result, transaction.revocationDate == nil {
                current.insert(transaction.productID)
            }
        }
        owned = current
    }
}
