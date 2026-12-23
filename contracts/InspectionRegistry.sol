
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract InspectionRegistry {
    enum Status {
        NONE,
        SUBMITTED,
        APPROVED,
        REVOKED,
        REJECTED
    }

    struct Record {
        address vendor;
        bytes32 evidenceHash;
        Status status;
        uint64 updatedAt;
    }

    address public immutable regulator;

    mapping(bytes32 => Record) public records;

    // Versioning
    mapping(bytes32 => uint256) public currentVersion;
    mapping(bytes32 => mapping(uint256 => bytes32))
        public evidenceHistory;

    event InspectionSubmitted(
        bytes32 indexed id,
        address indexed vendor,
        bytes32 evidenceHash
    );

    event StatusChanged(
        bytes32 indexed id,
        Status status
    );

    event InspectionResubmitted(
        bytes32 indexed id,
        uint256 version,
        bytes32 evidenceHash
    );

    error Unauthorized();
    error InvalidStatus();
    error EmptyEvidence();

    constructor(address regulator_) {
        require(regulator_ != address(0), "zero regulator");
        regulator = regulator_;
    }

    function submit(bytes32 id, bytes32 evidenceHash) external {
        if (evidenceHash == bytes32(0)) revert EmptyEvidence();

        Record storage record = records[id];

        if (record.status != Status.NONE) revert InvalidStatus();

        record.vendor = msg.sender;
        record.evidenceHash = evidenceHash;
        record.status = Status.SUBMITTED;
        record.updatedAt = uint64(block.timestamp);

        currentVersion[id] = 1;
        evidenceHistory[id][1] = evidenceHash;

        emit InspectionSubmitted(id, msg.sender, evidenceHash);
    }

    function approve(bytes32 id) external {
        if (msg.sender != regulator) revert Unauthorized();

        Record storage record = records[id];

        if (record.status != Status.SUBMITTED) revert InvalidStatus();

        record.status = Status.APPROVED;
        record.updatedAt = uint64(block.timestamp);

        emit StatusChanged(id, Status.APPROVED);
    }

    function revoke(bytes32 id) external {
        if (msg.sender != regulator) revert Unauthorized();

        Record storage record = records[id];

        if (record.status != Status.APPROVED) revert InvalidStatus();

        record.status = Status.REVOKED;
        record.updatedAt = uint64(block.timestamp);

        emit StatusChanged(id, Status.REVOKED);
    }

    // Regulator rejects an inspection
    function reject(bytes32 id) external {
        if (msg.sender != regulator) revert Unauthorized();

        Record storage record = records[id];

        if (record.status != Status.SUBMITTED) revert InvalidStatus();

        record.status = Status.REJECTED;
        record.updatedAt = uint64(block.timestamp);

        emit StatusChanged(id, Status.REJECTED);
    }

    // Original vendor resubmits a rejected inspection
    function resubmit(bytes32 id, bytes32 newEvidenceHash) external {
        if (newEvidenceHash == bytes32(0)) revert EmptyEvidence();

        Record storage record = records[id];

        if (msg.sender != record.vendor) revert Unauthorized();

        if (record.status != Status.REJECTED) revert InvalidStatus();

        uint256 newVersion = currentVersion[id] + 1;

        currentVersion[id] = newVersion;
        evidenceHistory[id][newVersion] = newEvidenceHash;

        record.evidenceHash = newEvidenceHash;
        record.status = Status.SUBMITTED;
        record.updatedAt = uint64(block.timestamp);

        emit InspectionResubmitted(
            id,
            newVersion,
            newEvidenceHash
        );

        emit StatusChanged(id, Status.SUBMITTED);
    }
}
