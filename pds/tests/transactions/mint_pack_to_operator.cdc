import NonFungibleToken from "NonFungibleToken"
import IPackNFT from "IPackNFT"
import PackNFT from "PackNFT"

transaction(distId: UInt64, commitHash: String) {
    prepare(signer: auth(BorrowValue) &Account) {
        let operator = signer.storage.borrow<auth(IPackNFT.Operate) &PackNFT.PackNFTOperator>(from: PackNFT.OperatorStoragePath)
            ?? panic("missing PackNFT operator")
        let collection = signer.storage.borrow<&PackNFT.Collection>(from: PackNFT.CollectionStoragePath)
            ?? panic("missing PackNFT collection")
        collection.deposit(token: <- operator.mint(distId: distId, commitHash: commitHash, issuer: signer.address))
    }
}
