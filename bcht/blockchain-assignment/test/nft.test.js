import { expect } from "chai";
import hre from "hardhat";

describe("MyNFT", function () {
  let nft, owner, addr1;

  beforeEach(async () => {
    [owner, addr1] = await hre.ethers.getSigners();
    const NFT = await hre.ethers.getContractFactory("MyNFT");
    nft = await NFT.deploy();
    await nft.waitForDeployment();
  });

  it("Mint and ownership", async () => {
    await nft.mintNFT(addr1.address, "https://example.com/1.json");
    expect(await nft.ownerOf(0n)).to.equal(addr1.address);
    expect(await nft.tokenURI(0n)).to.equal("https://example.com/1.json");
  });

  it("Enumerable list works", async () => {
    await nft.mintNFT(addr1.address, "uri1");
    await nft.mintNFT(addr1.address, "uri2");

    expect(await nft.balanceOf(addr1.address)).to.equal(2n);

    const t0 = await nft.tokenOfOwnerByIndex(addr1.address, 0n);
    const t1 = await nft.tokenOfOwnerByIndex(addr1.address, 1n);

    expect([t0, t1].map(x => x.toString())).to.deep.equal(["0", "1"]);
  });
});
