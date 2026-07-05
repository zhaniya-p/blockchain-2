// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

/**
 * @title QuadraticGovernor
 * @notice Governance contract where voting power = sqrt(token_balance)
 *         This reduces whale dominance compared to linear token-weighted voting.
 */
contract QuadraticGovernor {
    using Math for uint256;

    // Structs 

    struct Proposal {
        uint256 id;
        string  description;
        address proposer;
        uint256 startBlock;
        uint256 endBlock;
        uint256 forVotesLinear;
        uint256 againstVotesLinear;
        uint256 forVotesQuadratic;
        uint256 againstVotesQuadratic; 
        bool    executed;
        bool    canceled;
        mapping(address => bool) hasVoted;
    }

    // State 

    IERC20  public immutable token;
    uint256 public proposalCount;
    uint256 public votingPeriod = 45818; // ~1 week at 13s/block

    mapping(uint256 => Proposal) public proposals;

    // Events 

    event ProposalCreated(
        uint256 indexed proposalId,
        address indexed proposer,
        string  description,
        uint256 startBlock,
        uint256 endBlock
    );

    event VoteCast(
        address indexed voter,
        uint256 indexed proposalId,
        bool    support,
        uint256 tokenBalance,
        uint256 linearWeight,
        uint256 quadraticWeight
    );

    event ProposalExecuted(uint256 indexed proposalId);

    // Constructor 

    constructor(address _token) {
        token = IERC20(_token);
    }

    // Propose 

    /**
     * @notice Create a new governance proposal.
     * @param description Human-readable description of the proposal.
     */
    function propose(string calldata description) external returns (uint256) {
        proposalCount++;
        uint256 proposalId = proposalCount;

        Proposal storage p = proposals[proposalId];
        p.id          = proposalId;
        p.description = description;
        p.proposer    = msg.sender;
        p.startBlock  = block.number + 1;
        p.endBlock    = block.number + 1 + votingPeriod;

        emit ProposalCreated(
            proposalId,
            msg.sender,
            description,
            p.startBlock,
            p.endBlock
        );

        return proposalId;
    }

    // Vote 

    /**
     * @notice Cast a vote. Records BOTH linear and quadratic power for comparison.
     * @param proposalId Target proposal.
     * @param support    true = FOR, false = AGAINST.
     */
    function castVote(uint256 proposalId, bool support) external {
        Proposal storage p = proposals[proposalId];

        require(block.number >= p.startBlock, "Voting not started");
        require(block.number <= p.endBlock,   "Voting ended");
        require(!p.hasVoted[msg.sender],      "Already voted");
        require(!p.executed && !p.canceled,   "Proposal inactive");

        uint256 balance       = token.balanceOf(msg.sender);
        uint256 linearWeight  = balance;                    // 1 token = 1 vote
        uint256 quadraticWeight = _sqrt(balance);           // 1 token = sqrt(1) vote

        p.hasVoted[msg.sender] = true;

        if (support) {
            p.forVotesLinear    += linearWeight;
            p.forVotesQuadratic += quadraticWeight;
        } else {
            p.againstVotesLinear    += linearWeight;
            p.againstVotesQuadratic += quadraticWeight;
        }

        emit VoteCast(
            msg.sender,
            proposalId,
            support,
            balance,
            linearWeight,
            quadraticWeight
        );
    }

    // Results 

    /**
     * @notice Returns full voting results for both mechanisms.
     * @return forLin      Linear FOR votes.
     * @return againstLin  Linear AGAINST votes.
     * @return forQuad     Quadratic FOR votes.
     * @return againstQuad Quadratic AGAINST votes.
     * @return winnerLinear   true if FOR wins under linear voting.
     * @return winnerQuadratic true if FOR wins under quadratic voting.
     */
    function getResults(uint256 proposalId)
        external
        view
        returns (
            uint256 forLin,
            uint256 againstLin,
            uint256 forQuad,
            uint256 againstQuad,
            bool    winnerLinear,
            bool    winnerQuadratic
        )
    {
        Proposal storage p = proposals[proposalId];
        forLin      = p.forVotesLinear;
        againstLin  = p.againstVotesLinear;
        forQuad     = p.forVotesQuadratic;
        againstQuad = p.againstVotesQuadratic;
        winnerLinear    = forLin    > againstLin;
        winnerQuadratic = forQuad   > againstQuad;
    }

    /**
     * @notice Preview voting power for any address under both mechanisms.
     */
    function getVotingPower(address voter)
        external
        view
        returns (uint256 linear, uint256 quadratic)
    {
        uint256 balance = token.balanceOf(voter);
        linear    = balance;
        quadratic = _sqrt(balance);
    }

    // Execute 

    /**
     * @notice Execute a passed proposal (quadratic outcome is authoritative).
     */
    function execute(uint256 proposalId) external {
        Proposal storage p = proposals[proposalId];

        require(block.number > p.endBlock, "Voting not ended");
        require(!p.executed,               "Already executed");
        require(!p.canceled,               "Canceled");
        require(
            p.forVotesQuadratic > p.againstVotesQuadratic,
            "Proposal defeated"
        );

        p.executed = true;
        emit ProposalExecuted(proposalId);
    }

    // Internal

    /**
     * @dev Computes floor(sqrt(x)) using the Babylonian method.
     *      Gas-efficient integer square root — no floating point.
     */
    function _sqrt(uint256 x) internal pure returns (uint256) {
        if (x == 0) return 0;
        uint256 z = (x + 1) / 2;
        uint256 y = x;
        while (z < y) {
            y = z;
            z = (x / z + z) / 2;
        }
        return y;
    }

    // Admin 

    function setVotingPeriod(uint256 _blocks) external {
        // restrict to governance / timelock
        votingPeriod = _blocks;
    }
}
