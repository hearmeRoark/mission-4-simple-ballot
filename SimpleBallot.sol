//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract SimpleBallot{
    // Struct for the proposals
    struct Proposal{
            string name;
            uint voteCount;
    }

    // Struct for the voters
    struct Voter{
        bool hasVoted;
        uint votedProposalIndex;
    }

    address public chairperson;         // Deployer of contract
    mapping(address => Voter) public voters;   // Tracks each voter's status and vote
    Proposal[] public proposals;        // Dynamic array of proposals

    // Events allow external applications (frontends, scripts) to track activity
    // without constantly reading the blockchain.
    event VoteSubmitted(address indexed voter, uint proposalIndex);
    event NewProposalAdded(string proposalName);

    // Constructor initializes the chairperson and creates the proposals
    constructor(string[] memory proposalNames){
        chairperson = msg.sender;

        for(uint i=0; i < proposalNames.length; i++){
            proposals.push(Proposal({
                name: proposalNames[i],
                voteCount: 0
            }));
            emit NewProposalAdded(proposalNames[i]);
        }
    }

    // Vote for a proposal by its index (0, 1, 2, 3, ..)
    function vote(uint proposalIndex) public{
        // 'Voter storage sender' creates a reference to this voter's data in storage
        Voter storage sender = voters[msg.sender];

        require(!sender.hasVoted, "You have already voted.");
        require(proposalIndex < proposals.length, "Invalid proposal Index.");

        sender.hasVoted = true;
        sender.votedProposalIndex = proposalIndex;

        proposals[proposalIndex].voteCount += 1;

        emit VoteSubmitted(msg.sender, proposalIndex);
    }

    // Return Total Number of Proposals
    function getNumProposals() public view returns(uint){
        return proposals.length;
    }

    // Return details of a proposal by its index
    function getProposal(uint index) public view returns(Proposal memory){
        require(index < proposals.length, "Invalid index.");
        return proposals[index];
    }

    // Return the current winning proposal
    // Loops through all proposals and returns the one with the highest voteCount
    function winningProposal() public view returns(uint winnerIndex, string memory winnerName, uint winnerVotes){
        uint maxVotes = 0;
        uint winningIndex = 0;

        for(uint i=0; i < proposals.length; i++){
            if(proposals[i].voteCount > maxVotes){
                maxVotes = proposals[i].voteCount;
                winningIndex = i;
            }
        }

        Proposal memory winner = proposals[winningIndex];
        return(winningIndex, winner.name, winner.voteCount);
    }
}