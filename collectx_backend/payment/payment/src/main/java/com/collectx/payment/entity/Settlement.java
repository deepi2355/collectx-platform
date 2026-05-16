package com.collectx.payment.entity;

import com.collectx.payment.enums.ApprovalStatus;
import com.collectx.payment.enums.SettlementStatus;
import jakarta.persistence.*;
import lombok.Data;

@Entity
@Data
public class Settlement {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long settlementId;

    private Long loanAccountId;
    private Long agentId;            // ✅ required by frontend
    private Long customerId;         // ✅ required by frontend

    private Double settlementAmount; // ✅ renamed from offerAmount
    private Double waiverAmount;
    private String reason;           // ✅ renamed from termsJson

    @Enumerated(EnumType.STRING)
    private ApprovalStatus approvalStatus; // REQUESTED / APPROVED / REJECTED

    @Enumerated(EnumType.STRING)
    private SettlementStatus status;       // ACTIVE / COMPLETED
}
