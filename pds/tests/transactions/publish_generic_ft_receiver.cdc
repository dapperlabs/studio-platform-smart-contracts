import FungibleToken from "FungibleToken"
import MetadataViews from "MetadataViews"

transaction {
    prepare(signer: auth(IssueStorageCapabilityController, PublishCapability, UnpublishCapability) &Account) {
        let path = MetadataViews.getRoyaltyReceiverPublicPath()
        signer.capabilities.unpublish(path)
        signer.capabilities.publish(
            signer.capabilities.storage.issue<&{FungibleToken.Receiver}>(/storage/flowTokenVault),
            at: path
        )
    }
}
