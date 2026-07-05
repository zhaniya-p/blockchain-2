import { expect } from "chai";
import hre from "hardhat";

describe("Reentrancy Fix", function () {
  let vault, attack, owner, attacker;

  beforeEach(async () => {
    [owner, attacker] = await hre.ethers.getSigners();

    const Vault = await hre.ethers.getContractFactory("SafeVault");
    vault = await Vault.deploy();
    await vault.waitForDeployment();

    await vault.connect(owner).deposit({ value: hre.ethers.parseEther("5") });

    const Attack = await hre.ethers.getContractFactory("Attack");
    attack = await Attack.connect(attacker).deploy(await vault.getAddress());
    await attack.waitForDeployment();
  });

  it("Should prevent reentrancy attack", async () => {
    await expect(
      attack.connect(attacker).attack({
        value: hre.ethers.parseEther("1"),
      })
    ).to.be.reverted;
  });
});