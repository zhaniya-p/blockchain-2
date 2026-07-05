const { ethers } = require("hardhat");

async function main() {
  const Factory = await ethers.getContractFactory("Factory");
  
  console.log("Deploying Factory...");
  const factory = await Factory.deploy();
  await factory.waitForDeployment();
  
  const factoryAddress = await factory.getAddress();
  console.log("Factory deployed to:", factoryAddress);

  console.log("Testing CREATE deployment...");
  const tx1 = await factory.createChild("Child_via_Create", { value: ethers.parseEther("0.01") });
  const receipt1 = await tx1.wait();
  console.log("CREATE Gas Used:", receipt1.gasUsed.toString());

 
  const allDeployed = await factory.getDeployedContracts();
  console.log("Total deployed contracts:", allDeployed.length);
  console.log("Addresses:", allDeployed);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});