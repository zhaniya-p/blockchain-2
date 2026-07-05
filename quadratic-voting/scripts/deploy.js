const { ethers } = require("hardhat");

async function main() {
  const [whale, mid, retail] = await ethers.getSigners();
  console.log("Whale:", whale.address);
  console.log("Mid:  ", mid.address);
  console.log("Retail:", retail.address);

  const Token = await ethers.getContractFactory("MockERC20");
  const token = await Token.deploy();
  await token.waitForDeployment();
  console.log("Token:", await token.getAddress());

  const e18 = (n) => ethers.parseUnits(n.toString(), 18);
  await token.mint(whale.address,  e18(10_000_000));
  await token.mint(mid.address,    e18(250_000));
  await token.mint(retail.address, e18(4_000));
  console.log("Tokens minted");

  const Gov = await ethers.getContractFactory("QuadraticGovernor");
  const gov = await Gov.deploy(await token.getAddress());
  await gov.waitForDeployment();
  console.log("Governor:", await gov.getAddress());

  const tx = await gov.propose("Increase fee from 0.1% to 0.3%");
  const receipt = await tx.wait();
  const event = receipt.logs.find(l => l.fragment?.name === "ProposalCreated");
  const proposalId = event.args[0];
  console.log("ProposalId:", proposalId.toString());

  await ethers.provider.send("evm_mine", []); 
  await gov.connect(whale).castVote(proposalId, true);   // FOR
  await gov.connect(mid).castVote(proposalId, true);     // FOR
  await gov.connect(retail).castVote(proposalId, false); // AGAINST
  console.log("Votes cast");

  const r = await gov.getResults(proposalId);
  console.log("\n RESULTS ");
  console.log("Linear   FOR:", r.forLin.toString());
  console.log("Linear   AGAINST:", r.againstLin.toString());
  console.log("Quadratic FOR:", r.forQuad.toString());
  console.log("Quadratic AGAINST:", r.againstQuad.toString());
  console.log("Linear winner — FOR", r.winnerLinear);
  console.log("Quadratic winner — FOR", r.winnerQuadratic);
}

main().catch(console.error);