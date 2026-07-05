// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Voting {
    address public owner;
    bool public votingOpen;

    struct Candidate {
        string name;
        uint256 votes;
        bool exists;
    }

    mapping(uint256 => Candidate) public candidates; // id => Candidate
    uint256 public candidateCount;

    mapping(address => bool) public isWhitelisted;
    mapping(address => bool) public hasVoted;

    event CandidateAdded(uint256 indexed id, string name);
    event Whitelisted(address indexed voter, bool allowed);
    event VotingStatusChanged(bool open);
    event Voted(address indexed voter, uint256 indexed candidateId);

    modifier onlyOwner() {
        require(msg.sender == owner, "only owner");
        _;
    }

    modifier whenOpen() {
        require(votingOpen, "voting closed");
        _;
    }

    constructor() {
        owner = msg.sender;
        votingOpen = false;
    }

    function addCandidate(string calldata name) external onlyOwner {
        require(bytes(name).length > 0, "empty name");
        candidates[candidateCount] = Candidate({name: name, votes: 0, exists: true});
        emit CandidateAdded(candidateCount, name);
        candidateCount++;
    }

    function setWhitelist(address voter, bool allowed) external onlyOwner {
        isWhitelisted[voter] = allowed;
        emit Whitelisted(voter, allowed);
    }

    function openVoting() external onlyOwner {
        votingOpen = true;
        emit VotingStatusChanged(true);
    }

    function closeVoting() external onlyOwner {
        votingOpen = false;
        emit VotingStatusChanged(false);
    }

    function vote(uint256 candidateId) external whenOpen {
        require(isWhitelisted[msg.sender], "not whitelisted");
        require(!hasVoted[msg.sender], "already voted");
        require(candidates[candidateId].exists, "bad candidate");

        hasVoted[msg.sender] = true;
        candidates[candidateId].votes += 1;

        emit Voted(msg.sender, candidateId);
    }

    function getWinner() external view returns (uint256 winnerId, string memory winnerName, uint256 winnerVotes) {
        require(candidateCount > 0, "no candidates");

        uint256 bestId = 0;
        uint256 bestVotes = candidates[0].votes;

        for (uint256 i = 1; i < candidateCount; i++) {
            uint256 v = candidates[i].votes;
            if (v > bestVotes) {
                bestVotes = v;
                bestId = i;
            }
        }

        Candidate memory w = candidates[bestId];
        return (bestId, w.name, w.votes);
    }
}
