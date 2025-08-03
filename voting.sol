// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract Voting {
    address public admin;
    bool public votingStarted;
    bool public votingEnded;
    uint public votingStartTime;

    struct Candidate {
        string name;
        uint voteCount;
    }

    Candidate[] public candidates;
    mapping(address => bool) public hasVoted;

    event Voted(address indexed voter, uint indexed candidateIndex);
    event VotingStarted();
    event VotingEnded();

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this");
        _;
    }

    modifier whenVotingActive() {
        require(votingStarted && !votingEnded, "Voting not active");
        _;
    }

    constructor(string[] memory _candidateNames) {
        admin = msg.sender;
        for (uint i = 0; i < _candidateNames.length; i++) {
            candidates.push(Candidate({
                name: _candidateNames[i],
                voteCount: 0
            }));
        }
    }

    function startVoting() external onlyAdmin {
        require(!votingStarted, "Voting already started");
        votingStarted = true;
        votingStartTime = block.timestamp; // ⏱️ Set start time
        emit VotingStarted();
    }

    function endVoting() external {
        require(votingStarted && !votingEnded, "Voting not active or already ended");

        // Allow admin or anyone after 24 hours
        require(
           
              msg.sender == admin || block.timestamp >= votingStartTime + 1 minutes,

            "Only admin or after 24h"
        );

        votingEnded = true;
        emit VotingEnded();
    }

    function vote(uint candidateIndex) external whenVotingActive {
        require(!hasVoted[msg.sender], "You have already voted");
        require(candidateIndex < candidates.length, "Invalid candidate");

        hasVoted[msg.sender] = true;
        candidates[candidateIndex].voteCount++;

        emit Voted(msg.sender, candidateIndex);
    }

    function getCandidates() external view returns (Candidate[] memory) {
        return candidates;
    }

    function getWinner() external view returns (string memory winnerName, uint winnerVotes) {
        require(votingEnded, "Voting is not yet ended");

        uint maxVotes = 0;
        uint winnerIndex = 0;
        for (uint i = 0; i < candidates.length; i++) {
            if (candidates[i].voteCount > maxVotes) {
                maxVotes = candidates[i].voteCount;
                winnerIndex = i;
            }
        }
        return (candidates[winnerIndex].name, candidates[winnerIndex].voteCount);
    }
}
