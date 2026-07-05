const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("QuadraticGovernor", function () {
  let token, gov, whale, mid, retail, proposalId;

  before(async function () {
    [whale, mid, retail] = await ethers.getSigners();
    const Token = await ethers.getContractFactory("MockERC20");
    token = await Token.deploy();
    const e18 = (n) => ethers.parseUnits(n.toString(), 18);
    await token.mint(whale.address, e18(10_000_000));
    await token.mint(mid.address,   e18(250_000));
    await token.mint(retail.address,e18(4_000));
    const Gov = await ethers.getContractFactory("QuadraticGovernor");
    gov = await Gov.deploy(await token.getAddress());
    const tx = await gov.propose("Test proposal");
    const r = await tx.wait();
    const ev = r.logs.find(l => l.fragment?.name === "ProposalCreated");
    proposalId = ev.args[0];
    await ethers.provider.send("evm_mine", []);
  });

  it("Whale has 10x more linear power than quadratic", async function () {
    const [lin, quad] = await gov.getVotingPower(whale.address);
    const ratio = Number(lin) / Number(quad);
    expect(ratio).to.be.greaterThan(1000); // whale compressed
    console.log(`  Linear: ${lin}, Quadratic: ${quad}`);
  });

  it("Both mechanisms produce FOR winner", async function () {
    await gov.connect(whale).castVote(proposalId, true);
    await gov.connect(mid).castVote(proposalId, true);
    await gov.connect(retail).castVote(proposalId, false);
    const r = await gov.getResults(proposalId);
    expect(r.winnerLinear).to.equal(true);
    expect(r.winnerQuadratic).to.equal(true);
    console.log(`  Linear FOR%: ${(Number(r.forLin)*100/(Number(r.forLin)+Number(r.againstLin))).toFixed(2)}%`);
    console.log(`  Quad   FOR%: ${(Number(r.forQuad)*100/(Number(r.forQuad)+Number(r.againstQuad))).toFixed(2)}%`);
  });
});