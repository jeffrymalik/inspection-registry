
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./InspectionRegistry.sol";

// Contract untuk simulasi pemanggil selain regulator/vendor
contract NonRegulatorCaller {

    function approve(
        InspectionRegistry registry,
        bytes32 id
    ) external {
        registry.approve(id);
    }

    function reject(
        InspectionRegistry registry,
        bytes32 id
    ) external {
        registry.reject(id);
    }

    function resubmit(
        InspectionRegistry registry,
        bytes32 id,
        bytes32 evidenceHash
    ) external {
        registry.resubmit(id, evidenceHash);
    }
}

contract InspectionRegistryTest {

    InspectionRegistry registry;

    bytes32 id = keccak256("LIFT-01");
    bytes32 evidence = keccak256("report-v1");

    // Setup sebelum setiap pengujian
    function setUp() public {
        registry = new InspectionRegistry(address(this));
    }

    // =========================================
    // ORIGINAL TESTS
    // =========================================

    // Test 1: Submit dan approve berhasil
    function testSubmitThenApprove() public {
        registry.submit(id, evidence);
        registry.approve(id);

        (
            address vendor,
            bytes32 storedEvidence,
            InspectionRegistry.Status status,
            uint64 updatedAt
        ) = registry.records(id);

        require(vendor == address(this), "wrong vendor");
        require(storedEvidence == evidence, "wrong evidence");

        require(
            status == InspectionRegistry.Status.APPROVED,
            "record should be approved"
        );

        require(updatedAt > 0, "timestamp should be set");
    }

    // Test 2: Approve record yang belum pernah disubmit harus gagal
    function testApproveUnknownReverts() public {
        (bool success, ) = address(registry).call(
            abi.encodeCall(registry.approve, (id))
        );

        require(!success, "approve unknown must revert");
    }

    // Test 3: Duplicate submission harus gagal
    function testDuplicateSubmissionReverts() public {
        registry.submit(id, evidence);

        (bool success, ) = address(registry).call(
            abi.encodeCall(
                registry.submit,
                (id, evidence)
            )
        );

        require(!success, "duplicate submit must revert");
    }

    // Test 4: Non-regulator tidak boleh melakukan approve
    function testNonRegulatorCannotApprove() public {
        registry.submit(id, evidence);

        NonRegulatorCaller caller = new NonRegulatorCaller();

        (bool success, ) = address(caller).call(
            abi.encodeCall(
                caller.approve,
                (registry, id)
            )
        );

        require(!success, "non-regulator must not approve");

        (
            ,
            ,
            InspectionRegistry.Status status,

        ) = registry.records(id);

        require(
            status == InspectionRegistry.Status.SUBMITTED,
            "state must remain submitted"
        );
    }

    // =========================================
    // CHALLENGE C: RESUBMISSION & VERSIONING
    // =========================================

    // Test 5: Regulator berhasil menolak inspeksi
    function testRejectInspection() public {
        registry.submit(id, evidence);

        registry.reject(id);

        (
            ,
            ,
            InspectionRegistry.Status status,

        ) = registry.records(id);

        require(
            status == InspectionRegistry.Status.REJECTED,
            "record should be rejected"
        );
    }

    // Test 6: Vendor berhasil melakukan resubmission
    function testResubmitCreatesNewVersion() public {
        registry.submit(id, evidence);

        registry.reject(id);

        bytes32 newEvidence = keccak256("report-v2");

        registry.resubmit(id, newEvidence);

        (
            address vendor,
            bytes32 storedEvidence,
            InspectionRegistry.Status status,
            uint64 updatedAt
        ) = registry.records(id);

        require(
            vendor == address(this),
            "vendor should remain the same"
        );

        require(
            storedEvidence == newEvidence,
            "new evidence not stored"
        );

        require(
            status == InspectionRegistry.Status.SUBMITTED,
            "record should be submitted again"
        );

        require(
            updatedAt > 0,
            "timestamp should be set"
        );

        require(
            registry.currentVersion(id) == 2,
            "wrong version"
        );
    }

    // Test 7: Riwayat dokumen versi sebelumnya tidak tertimpa
    function testVersionHistoryPreserved() public {
        registry.submit(id, evidence);

        registry.reject(id);

        bytes32 newEvidence = keccak256("report-v2");

        registry.resubmit(id, newEvidence);

        require(
            registry.evidenceHistory(id, 1) == evidence,
            "version 1 history changed"
        );

        require(
            registry.evidenceHistory(id, 2) == newEvidence,
            "version 2 history missing"
        );

        require(
            registry.currentVersion(id) == 2,
            "current version should be 2"
        );
    }

    // Test 8: Vendor lain tidak boleh melakukan resubmission
    function testOtherVendorCannotResubmit() public {
        registry.submit(id, evidence);

        registry.reject(id);

        NonRegulatorCaller caller = new NonRegulatorCaller();

        (bool success, ) = address(caller).call(
            abi.encodeCall(
                caller.resubmit,
                (
                    registry,
                    id,
                    keccak256("report-v2")
                )
            )
        );

        require(
            !success,
            "other vendor must not resubmit"
        );

        (
            ,
            bytes32 storedEvidence,
            InspectionRegistry.Status status,

        ) = registry.records(id);

        require(
            storedEvidence == evidence,
            "original evidence changed"
        );

        require(
            status == InspectionRegistry.Status.REJECTED,
            "state must remain rejected"
        );
    }

    // Test 9: Resubmission tanpa rejection harus gagal
    function testResubmitWithoutRejectionReverts() public {
        registry.submit(id, evidence);

        (bool success, ) = address(registry).call(
            abi.encodeCall(
                registry.resubmit,
                (
                    id,
                    keccak256("report-v2")
                )
            )
        );

        require(
            !success,
            "resubmit must require rejection"
        );
    }

    // Test 10: Non-regulator tidak boleh melakukan rejection
    function testNonRegulatorCannotReject() public {
        registry.submit(id, evidence);

        NonRegulatorCaller caller = new NonRegulatorCaller();

        (bool success, ) = address(caller).call(
            abi.encodeCall(
                caller.reject,
                (registry, id)
            )
        );

        require(
            !success,
            "non-regulator must not reject"
        );

        (
            ,
            ,
            InspectionRegistry.Status status,

        ) = registry.records(id);

        require(
            status == InspectionRegistry.Status.SUBMITTED,
            "state must remain submitted"
        );
    }
}
