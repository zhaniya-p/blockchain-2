const { ethers, upgrades } = require("hardhat");

async function main() {
  console.log("Starting UUPS Proxy Test");

  const LogicV1 = await ethers.getContractFactory("LogicV1");
  console.log("Deploying LogicV1 via Proxy...");
  
  const proxy = await upgrades.deployProxy(LogicV1, [], { kind: 'uups' });
  await proxy.waitForDeployment();
  
  const proxyAddress = await proxy.getAddress();
  console.log("Proxy deployed to:", proxyAddress);

  console.log("Calling increment() in V1...");
  const incTx = await proxy.increment();
  await incTx.wait();
  
  let counter = await proxy.get();
  console.log("Counter value in V1:", counter.toString());

  console.log("Upgrading to LogicV2...");
  const LogicV2 = await ethers.getContractFactory("LogicV2");
  
  const upgraded = await upgrades.upgradeProxy(proxyAddress, LogicV2);
  await upgraded.waitForDeployment();
  console.log("Contract successfully upgraded to V2!");

  counter = await upgraded.get();
  console.log("Counter after upgrade:", counter.toString());

  console.log("Calling decrement() from V2 logic...");
  const decTx = await upgraded.decrement();
  await decTx.wait();
  
  counter = await upgraded.get();
  console.log("Counter after decrement:", counter.toString());

  console.log("Test Finished Successfully");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});