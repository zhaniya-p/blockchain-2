// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./ThankYouToken.sol";

/**
 * University Event Support Platform (testnet only).
 */
contract EventSupport {
    struct UniEvent {
        address organizer;
        string title;
        uint256 budgetGoalWei;
        uint256 deadline;
        uint256 totalSupportedWei;
        bool finalized;
        bool goalReached;
    }

    ThankYouToken public immutable thankYouToken;

    uint256 public eventCount;
    mapping(uint256 => UniEvent) public eventsData;

    // eventId => supporter => supportedWei
    mapping(uint256 => mapping(address => uint256)) public supportOf;

    // If rewardRate = 100e18 => 1 ETH gives 100 tokens
    uint256 public immutable rewardRate;

    event EventCreated(uint256 indexed eventId, address indexed organizer, string title, uint256 goalWei, uint256 deadline);
    event Supported(uint256 indexed eventId, address indexed supporter, uint256 amountWei);
    event Finalized(uint256 indexed eventId, bool goalReached, uint256 totalSupportedWei);

    modifier eventExists(uint256 eventId) {
        require(eventId > 0 && eventId <= eventCount, "Invalid eventId");
        _;
    }

    modifier onlyOrganizer(uint256 eventId) {
        require(eventsData[eventId].organizer == msg.sender, "Not organizer");
        _;
    }

    constructor(address tokenAddress, uint256 rewardRate_) {
        require(tokenAddress != address(0), "Token addr=0");
        require(rewardRate_ > 0, "Reward rate=0");
        thankYouToken = ThankYouToken(tokenAddress);
        rewardRate = rewardRate_;
    }

    function createEvent(string calldata title, uint256 budgetGoalWei, uint256 durationSeconds)
        external
        returns (uint256 eventId)
    {
        require(bytes(title).length > 0, "Empty title");
        require(budgetGoalWei > 0, "Goal=0");
        require(durationSeconds > 0, "Duration=0");

        eventCount += 1;
        eventId = eventCount;

        eventsData[eventId] = UniEvent({
            organizer: msg.sender,
            title: title,
            budgetGoalWei: budgetGoalWei,
            deadline: block.timestamp + durationSeconds,
            totalSupportedWei: 0,
            finalized: false,
            goalReached: false
        });

        emit EventCreated(eventId, msg.sender, title, budgetGoalWei, block.timestamp + durationSeconds);
    }

    function supportEvent(uint256 eventId) external payable eventExists(eventId) {
        UniEvent storage e = eventsData[eventId];
        require(block.timestamp < e.deadline, "Event ended");
        require(!e.finalized, "Finalized");
        require(msg.value > 0, "No ETH sent");

        e.totalSupportedWei += msg.value;
        supportOf[eventId][msg.sender] += msg.value;

        emit Supported(eventId, msg.sender, msg.value);
    }

    function finalizeEvent(uint256 eventId) external eventExists(eventId) {
        UniEvent storage e = eventsData[eventId];
        require(!e.finalized, "Already finalized");
        require(block.timestamp >= e.deadline, "Too early");

        e.finalized = true;
        e.goalReached = (e.totalSupportedWei >= e.budgetGoalWei);

        emit Finalized(eventId, e.goalReached, e.totalSupportedWei);
    }

    function withdrawFunds(uint256 eventId) external eventExists(eventId) onlyOrganizer(eventId) {
        UniEvent storage e = eventsData[eventId];
        require(e.finalized, "Not finalized");
        require(e.goalReached, "Goal not reached");
        require(e.totalSupportedWei > 0, "Nothing to withdraw");

        uint256 amount = e.totalSupportedWei;
        e.totalSupportedWei = 0;

        (bool ok, ) = msg.sender.call{value: amount}("");
        require(ok, "ETH transfer failed");
    }

    function claimThankYouTokens(uint256 eventId) external eventExists(eventId) {
        UniEvent storage e = eventsData[eventId];
        require(e.finalized, "Finalize first");

        uint256 supportedWei = supportOf[eventId][msg.sender];
        require(supportedWei > 0, "No support");

        supportOf[eventId][msg.sender] = 0;

        uint256 tokenAmount = (supportedWei * rewardRate) / 1e18;
        thankYouToken.mint(msg.sender, tokenAmount);
    }

    function getEvent(uint256 eventId)
        external
        view
        eventExists(eventId)
        returns (address organizer, string memory title, uint256 goalWei, uint256 deadline, uint256 totalWei, bool finalized, bool goalReached)
    {
        UniEvent memory e = eventsData[eventId];
        return (e.organizer, e.title, e.budgetGoalWei, e.deadline, e.totalSupportedWei, e.finalized, e.goalReached);
    }

    receive() external payable {
        revert("Use supportEvent()");
    }
}