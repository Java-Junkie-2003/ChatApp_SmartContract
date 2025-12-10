// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Chat {
    struct Message {
        address from;
        address to;
        string content;
        uint256 timestamp;
    }

    mapping(bytes32 => Message[]) private conversations;

    event MessageSent(
        address indexed from,
        address indexed to,
        string content,
        uint256 timestamp
    );

    function getConversationId(address user1, address user2) public pure returns (bytes32) {
        require(user1 != user2, "Users must be different");
        return user1 < user2
            ? keccak256(abi.encodePacked(user1, user2))
            : keccak256(abi.encodePacked(user2, user1));
    }

    function sendMessage(address _to, string calldata _content) external {
        require(_to != address(0), "Invalid address");
        require(_to != msg.sender, "Cannot send to yourself");
        require(bytes(_content).length > 0, "Empty message");

        bytes32 convId = getConversationId(msg.sender, _to);

        Message memory msgObj = Message({
            from: msg.sender,
            to: _to,
            content: _content,
            timestamp: block.timestamp
        });

        conversations[convId].push(msgObj);

        emit MessageSent(msg.sender, _to, _content, block.timestamp);
    }

    function getMessages(address _other)
        external
        view
        returns (Message[] memory)
    {
        require(_other != address(0), "Invalid address");
        require(_other != msg.sender, "Cannot get convo with yourself");

        bytes32 convId = getConversationId(msg.sender, _other);
        return conversations[convId];
    }
}
