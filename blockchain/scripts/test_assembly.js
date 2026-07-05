const { ethers } = require("hardhat");

async function main() {
  const AssemblyTask = await ethers.getContractFactory("AssemblyTask");
  const task = await AssemblyTask.deploy();
  await task.waitForDeployment();

  console.log("AssemblyTask deployed to:", await task.getAddress());

  // test case 1: bitwise logic (isEven)
  const check1 = await task.checkIsEven(10); 
  const check2 = await task.checkIsEven(7);  
  console.log("Is 10 even? (Yul check):", check1);
  console.log("Is 7 even? (Yul check):", check2);

  // test case 2: direct storage access
  console.log("Updating storage via sstore...");
  await task.assemblyOperations(555);
  const val = await task.value();
  console.log("Stored value:", val.toString());
}

main().catch(console.error);