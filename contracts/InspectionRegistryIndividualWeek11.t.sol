// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {InspectionRegistryV2} from "./InspectionRegistryV2.sol";
import {VmWeek10} from "./InspectionRegistryV2.t.sol";

// Test individual minggu ke-11.
// Requirement: hanya regulator yang boleh mencabut inspeksi yang sudah APPROVED.
contract InspectionRegistryIndividualWeek11Test {
    VmWeek10 constant vm = VmWeek10(address(uint160(uint256(keccak256("hevm cheat code")))));

    InspectionRegistryV2 registry;

    address constant VENDOR = address(0xBEEF);
    address constant REGULATOR = address(0xCAFE);
    bytes32 constant VENDOR_ROLE = keccak256("VENDOR_ROLE");
    bytes32 constant REGULATOR_ROLE = keccak256("REGULATOR_ROLE");
    bytes32 constant ID = keccak256("LIFT-01");
    bytes32 constant EVIDENCE = keccak256("report-v1");
    bytes32 constant REASON = keccak256("vendor-wants-revoke");

    function setUp() public {
        vm.warp(1000);
        registry = new InspectionRegistryV2(address(this), REGULATOR);
        registry.grantRole(VENDOR_ROLE, VENDOR);
    }

    function _snapshot() internal view returns (bytes32) {
        (
            address vendor,
            bytes32 evidence,
            InspectionRegistryV2.Status status,
            uint64 updatedAt
        ) = registry.records(ID);
        return
            keccak256(
                abi.encode(vendor, evidence, status, updatedAt, registry.revocationReasons(ID))
            );
    }

    function testVendorCannotRevokeApprovedInspection() public {
        // Arrange: status APPROVED dan alasan valid, sehingga hanya role yang salah.
        vm.prank(VENDOR);
        registry.submit(ID, EVIDENCE);
        vm.prank(REGULATOR);
        registry.approve(ID);
        bytes32 beforeRecord = _snapshot();
        vm.warp(2000);
        vm.recordLogs();

        // Act: vendor mencoba mencabut persetujuan.
        vm.prank(VENDOR);
        (bool ok, bytes memory data) = address(registry).call(
            abi.encodeCall(registry.revoke, (ID, REASON))
        );

        // Assert: error tepat, tidak ada event, seluruh field dan alasan tetap.
        require(!ok, "vendor revoked an approved inspection");
        require(
            keccak256(data) ==
                keccak256(
                    abi.encodeWithSignature(
                        "AccessControlUnauthorizedAccount(address,bytes32)",
                        VENDOR,
                        REGULATOR_ROLE
                    )
                ),
            "wrong error"
        );
        require(vm.getRecordedLogs().length == 0, "unexpected contract log");
        require(_snapshot() == beforeRecord, "record changed");
    }
}
