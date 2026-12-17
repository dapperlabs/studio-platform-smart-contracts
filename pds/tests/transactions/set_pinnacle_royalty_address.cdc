import Pinnacle from "Pinnacle"

transaction(address: Address) {
    prepare(signer: auth(BorrowValue) &Account) {
        let admin = signer.storage.borrow<auth(Pinnacle.Operate) &Pinnacle.Admin>(from: Pinnacle.AdminStoragePath)
            ?? panic("missing Pinnacle admin")
        admin.setRoyaltyAddress(address)
    }
}
