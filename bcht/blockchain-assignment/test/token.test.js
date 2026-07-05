import { expect } from "chai";
import hre from "hardhat";

describe("MyToken", function () {
  let token, owner, addr1;

  beforeEach(async () => {
    [owner, addr1] = await hre.ethers.getSigners();
    const Token = await hre.ethers.getContractFactory("MyToken");
    token = await Token.deploy();
    await token.waitForDeployment();
  });

  it("Owner has initial supply", async () => {
    const bal = await token.balanceOf(owner.address);
    expect(bal).to.be.gt(0n);
  });

  it("Transfer works", async () => {
    await token.transfer(addr1.address, 100n);
    expect(await token.balanceOf(addr1.address)).to.equal(100n);
  });

  it("Mint onlyOwner", async () => {
    await token.mint(addr1.address, 500n);
    expect(await token.balanceOf(addr1.address)).to.equal(500n);
  });

  it("transferFrom with allowance", async () => {
    await token.approve(addr1.address, 200n);
    await token.connect(addr1).transferFrom(owner.address, addr1.address, 200n);
    expect(await token.balanceOf(addr1.address)).to.equal(200n);
  });

  it("transferFrom should revert without approval", async () => {
    await expect(
      token.connect(addr1).transferFrom(owner.address, addr1.address, 1n)
    ).to.be.reverted;
  });
});
