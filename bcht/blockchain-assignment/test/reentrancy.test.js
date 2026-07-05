import { expect } from "chai";
import hre from "hardhat";

describe("Reentrancy Attack", function () {
  let vault, attack, owner, attacker;

  beforeEach(async () => {
    [owner, attacker] = await hre.ethers.getSigners();

    const Vault = await hre.ethers.getContractFactory("VulnerableVault");
    vault = await Vault.deploy();
    await vault.waitForDeployment();

    // owner deposits 5 ETH
    await vault.connect(owner).deposit({ value: hre.ethers.parseEther("5") });

    const Attack = await hre.ethers.getContractFactory("Attack");
    attack = await Attack.connect(attacker).deploy(await vault.getAddress());
    await attack.waitForDeployment();
  });

  it("Should drain funds using reentrancy", async () => {
    const vaultBalanceBefore = await hre.ethers.provider.getBalance(
      await vault.getAddress()
    );

    expect(vaultBalanceBefore).to.equal(hre.ethers.parseEther("5"));

    // attacker attacks with 1 ETH
    await attack.connect(attacker).attack({
      value: hre.ethers.parseEther("1"),
    });

    const vaultBalanceAfter = await hre.ethers.provider.getBalance(
      await vault.getAddress()
    );

    expect(vaultBalanceAfter).to.equal(0n);
  });
});
