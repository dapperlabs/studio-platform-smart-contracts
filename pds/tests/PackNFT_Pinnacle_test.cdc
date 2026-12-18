import Test
import BlockchainHelpers
import "MetadataViews"
import "PackNFT"
import "Pinnacle"

access(all) let admin = Test.getAccount(0x0000000000000007)

access(all) fun setup() {
    var err = Test.deployContract(name: "IPackNFT", path: "../contracts/IPackNFT.cdc", arguments: [])
    Test.expect(err, Test.beNil())

    err = Test.deployContract(name: "Pinnacle", path: "../contracts/imports/Pinnacle.cdc", arguments: [UInt64(259200)])
    Test.expect(err, Test.beNil())

    err = Test.deployContract(
        name: "PackNFT",
        path: "../contracts/PackNFT_Pinnacle.cdc",
        arguments: [
            /storage/PinnaclePackNFTCollection,
            /public/PinnaclePackNFTCollectionPub,
            /public/PinnaclePackNFTIPackNFTCollectionPub,
            /storage/PinnaclePackNFTOperator,
            "test"
        ]
    )
    Test.expect(err, Test.beNil())

    executeAs(admin, "transactions/publish_generic_ft_receiver.cdc", [])
}

access(all) fun executeAs(_ signer: Test.TestAccount, _ path: String, _ args: [AnyStruct]) {
    let tx = Test.Transaction(
        code: Test.readFile(path),
        authorizers: [signer.address],
        signers: [signer],
        arguments: args
    )
    Test.expect(Test.executeTransaction(tx), Test.beSucceeded())
}

access(all) fun mintPack(): UInt64 {
    executeAs(admin, "transactions/mint_pack_to_operator.cdc", [UInt64(1), "f00d"])
    let minted = Test.eventsOfType(Type<PackNFT.Minted>())
    return (minted[minted.length - 1] as! PackNFT.Minted).id
}

access(all) fun royaltiesOf(_ id: UInt64): {String: AnyStruct} {
    let res = executeScript("scripts/get_pack_royalties.cdc", [admin.address, id])
    Test.expect(res, Test.beSucceeded())
    return res.returnValue! as! {String: AnyStruct}
}

access(all) fun testPackResolvesPinnacleRoyalty() {
    let id = mintPack()
    let info = royaltiesOf(id)

    Test.assertEqual(true, info["listsRoyaltiesView"]! as! Bool)
    Test.assertEqual(1, info["count"]! as! Int)
    Test.assertEqual(0.075, info["cut"]! as! UFix64)
    Test.assertEqual("Pinnacle marketplace royalty", info["description"]! as! String)
    Test.assertEqual(Pinnacle.royaltyAddress, info["receiverAddress"]! as! Address)
    Test.assertEqual(admin.address, info["receiverAddress"]! as! Address)
    Test.assertEqual(true, info["receiverValid"]! as! Bool)
    Test.assertEqual("A.0000000000000003.FlowToken.Vault", info["receiverType"]! as! String)
}

access(all) fun testPackRoyaltyFollowsPinnacleRoyaltyAddress() {
    let newReceiver = Test.createAccount()
    executeAs(admin, "transactions/set_pinnacle_royalty_address.cdc", [newReceiver.address])
    executeAs(newReceiver, "transactions/publish_generic_ft_receiver.cdc", [])

    let id = mintPack()
    let info = royaltiesOf(id)

    Test.assertEqual(newReceiver.address, info["receiverAddress"]! as! Address)
    Test.assertEqual(true, info["receiverValid"]! as! Bool)
    Test.assertEqual(0.075, info["cut"]! as! UFix64)
}
