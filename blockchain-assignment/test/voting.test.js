import { expect } from "chai";
import hre from "hardhat";

describe("Voting (Industry Use Case)", function () {
  let voting;
  let owner, voter1, voter2, attacker;

  beforeEach(async () => {
    [owner, voter1, voter2, attacker] = await hre.ethers.getSigners();
    const Voting = await hre.ethers.getContractFactory("Voting");
    voting = await Voting.deploy();
    await voting.waitForDeployment();
  });

  it("Owner can add candidates", async () => {
    await voting.addCandidate("Alice");
    await voting.addCandidate("Bob");
    expect(await voting.candidateCount()).to.equal(2n);

    const c0 = await voting.candidates(0);
    expect(c0.name).to.equal("Alice");
  });

  it("Non-owner cannot add candidates", async () => {
    await expect(voting.connect(attacker).addCandidate("X")).to.be.revertedWith("only owner");
  });

  it("Owner can whitelist voters", async () => {
    await voting.setWhitelist(voter1.address, true);
    expect(await voting.isWhitelisted(voter1.address)).to.equal(true);
  });

  it("Voting must be open", async () => {
    await voting.addCandidate("Alice");
    await voting.setWhitelist(voter1.address, true);

    await expect(voting.connect(voter1).vote(0)).to.be.revertedWith("voting closed");
  });

  it("Whitelisted voter can vote once", async () => {
    await voting.addCandidate("Alice");
    await voting.openVoting();
    await voting.setWhitelist(voter1.address, true);

    await voting.connect(voter1).vote(0);
    await expect(voting.connect(voter1).vote(0)).to.be.revertedWith("already voted");

    const c0 = await voting.candidates(0);
    expect(c0.votes).to.equal(1n);
  });

  it("Non-whitelisted cannot vote", async () => {
    await voting.addCandidate("Alice");
    await voting.openVoting();

    await expect(voting.connect(attacker).vote(0)).to.be.revertedWith("not whitelisted");
  });

  it("Bad candidate id reverts", async () => {
    await voting.addCandidate("Alice");
    await voting.openVoting();
    await voting.setWhitelist(voter1.address, true);

    await expect(voting.connect(voter1).vote(999)).to.be.revertedWith("bad candidate");
  });

  it("Winner is computed correctly", async () => {
    await voting.addCandidate("Alice");
    await voting.addCandidate("Bob");

    await voting.setWhitelist(voter1.address, true);
    await voting.setWhitelist(voter2.address, true);

    await voting.openVoting();
    await voting.connect(voter1).vote(1); // Bob
    await voting.connect(voter2).vote(1); // Bob again

    const [id, name, votes] = await voting.getWinner();
    expect(id).to.equal(1n);
    expect(name).to.equal("Bob");
    expect(votes).to.equal(2n);
  });
});
