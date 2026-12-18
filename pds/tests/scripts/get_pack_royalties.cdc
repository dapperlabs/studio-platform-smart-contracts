import MetadataViews from "MetadataViews"
import NonFungibleToken from "NonFungibleToken"
import PackNFT from "PackNFT"

access(all) fun main(owner: Address, id: UInt64): {String: AnyStruct} {
    let collection = getAccount(owner).capabilities.borrow<&{NonFungibleToken.CollectionPublic}>(PackNFT.CollectionPublicPath)
        ?? panic("missing PackNFT collection")
    let nft = collection.borrowNFT(id) ?? panic("missing pack")
    let royalties = (nft.resolveView(Type<MetadataViews.Royalties>()) as! MetadataViews.Royalties?
        ?? panic("pack does not resolve Royalties")).getRoyalties()
    let first = royalties[0]
    return {
        "listsRoyaltiesView": nft.getViews().contains(Type<MetadataViews.Royalties>()),
        "count": royalties.length,
        "cut": first.cut,
        "description": first.description,
        "receiverAddress": first.receiver.address,
        "receiverValid": first.receiver.check(),
        "receiverType": first.receiver.borrow()?.getType()?.identifier ?? ""
    }
}
