import hre from "hardhat";

describe("Gas comparison: MyToken vs MyTokenOptimized", function () {
  it("Compare mint/transfer/approve gas", async () => {
    const [owner, user] = await hre.ethers.getSigners();

    // Deploy original
    const Token = await hre.ethers.getContractFactory("MyToken");
    const token = await Token.deploy();
    await token.waitForDeployment();

    // Deploy optimized
    const TokenOpt = await hre.ethers.getContractFactory("MyTokenOptimized");
    const tokenOpt = await TokenOpt.deploy();
    await tokenOpt.waitForDeployment();

    // Compare mint (owner-only)
    await token.mint(user.address, hre.ethers.parseUnits("10", 18));
    await tokenOpt.mint(user.address, hre.ethers.parseUnits("10", 18));

    // Compare approve
    await token.connect(user).approve(owner.address, hre.ethers.parseUnits("5", 18));
    await tokenOpt.connect(user).approve(owner.address, hre.ethers.parseUnits("5", 18));

    // Compare transfer
    await token.connect(user).transfer(owner.address, hre.ethers.parseUnits("1", 18));
    await tokenOpt.connect(user).transfer(owner.address, hre.ethers.parseUnits("1", 18));
  });
});
