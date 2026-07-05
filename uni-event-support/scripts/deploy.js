const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deployer:", deployer.address);

  // 1) Deploy token
  const Token = await hre.ethers.getContractFactory("ThankYouToken");
  const token = await Token.deploy("Thank You Token", "TYT");
  await token.waitForDeployment();
  const tokenAddr = await token.getAddress();
  console.log("ThankYouToken:", tokenAddr);

  // 2) Deploy EventSupport
  const rewardRate = hre.ethers.parseUnits("100", 18); // 100 TYT / 1 ETH
  const EventSupport = await hre.ethers.getContractFactory("EventSupport");
  const platform = await EventSupport.deploy(tokenAddr, rewardRate);
  await platform.waitForDeployment();
  const platformAddr = await platform.getAddress();
  console.log("EventSupport:", platformAddr);

  // 3) Transfer token ownership to platform so only it can mint
  const tx = await token.transferOwnership(platformAddr);
  await tx.wait();
  console.log("Token ownership transferred to:", platformAddr);
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});