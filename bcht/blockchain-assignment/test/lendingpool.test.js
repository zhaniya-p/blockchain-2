import { expect } from "chai";
import hre from "hardhat";

describe("LendingPool (Mini DeFi)", function () {
  let token, pool;
  let owner, user1, user2;

  beforeEach(async () => {
    [owner, user1, user2] = await hre.ethers.getSigners();

    // Deploy ERC20 token
    const Token = await hre.ethers.getContractFactory("MyToken");
    token = await Token.deploy();
    await token.waitForDeployment();

    // Give some tokens to users
    await token.transfer(user1.address, hre.ethers.parseUnits("1000", 18));
    await token.transfer(user2.address, hre.ethers.parseUnits("500", 18));

    // Deploy pool with token address
    const Pool = await hre.ethers.getContractFactory("LendingPool");
    pool = await Pool.deploy(await token.getAddress());
    await pool.waitForDeployment();
  });

  it("Should set token address correctly", async () => {
    expect(await pool.token()).to.equal(await token.getAddress());
  });

  it("Deposit: user must approve first", async () => {
    const amt = hre.ethers.parseUnits("10", 18);
    await expect(pool.connect(user1).deposit(amt)).to.be.reverted;
  });

  it("Deposit: amount=0 should revert", async () => {
    await expect(pool.connect(user1).deposit(0n)).to.be.revertedWith("amount=0");
  });

  it("Deposit updates user deposits and totalDeposited", async () => {
    const amt = hre.ethers.parseUnits("10", 18);

    await token.connect(user1).approve(await pool.getAddress(), amt);
    await pool.connect(user1).deposit(amt);

    expect(await pool.deposits(user1.address)).to.equal(amt);
    expect(await pool.totalDeposited()).to.equal(amt);
  });

  it("Deposit emits event", async () => {
    const amt = hre.ethers.parseUnits("7", 18);

    await token.connect(user1).approve(await pool.getAddress(), amt);

    await expect(pool.connect(user1).deposit(amt))
      .to.emit(pool, "Deposited")
      .withArgs(user1.address, amt);
  });

  it("Withdraw: cannot withdraw more than deposited", async () => {
    const dep = hre.ethers.parseUnits("5", 18);
    const tooMuch = hre.ethers.parseUnits("6", 18);

    await token.connect(user1).approve(await pool.getAddress(), dep);
    await pool.connect(user1).deposit(dep);

    await expect(pool.connect(user1).withdraw(tooMuch))
      .to.be.revertedWith("insufficient deposit");
  });

  it("Withdraw updates balances correctly", async () => {
    const dep = hre.ethers.parseUnits("20", 18);
    const wd  = hre.ethers.parseUnits("8", 18);

    const poolAddr = await pool.getAddress();

    // Before
    const userBalBefore = await token.balanceOf(user1.address);
    expect(userBalBefore).to.be.gt(0n);

    await token.connect(user1).approve(poolAddr, dep);
    await pool.connect(user1).deposit(dep);

    // Pool received tokens
    expect(await token.balanceOf(poolAddr)).to.equal(dep);

    await pool.connect(user1).withdraw(wd);

    // Deposits decreased
    expect(await pool.deposits(user1.address)).to.equal(dep - wd);
    // totalDeposited decreased
    expect(await pool.totalDeposited()).to.equal(dep - wd);

    // User got tokens back
    const userBalAfter = await token.balanceOf(user1.address);
    expect(userBalAfter).to.equal(userBalBefore - dep + wd);
  });

  it("Multiple users deposit accumulates totalDeposited", async () => {
    const a1 = hre.ethers.parseUnits("11", 18);
    const a2 = hre.ethers.parseUnits("4", 18);

    await token.connect(user1).approve(await pool.getAddress(), a1);
    await token.connect(user2).approve(await pool.getAddress(), a2);

    await pool.connect(user1).deposit(a1);
    await pool.connect(user2).deposit(a2);

    expect(await pool.totalDeposited()).to.equal(a1 + a2);
    expect(await pool.deposits(user1.address)).to.equal(a1);
    expect(await pool.deposits(user2.address)).to.equal(a2);
  });
});
