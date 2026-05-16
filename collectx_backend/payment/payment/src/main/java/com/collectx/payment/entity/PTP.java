package com.collectx.payment.entity;

import com.collectx.payment.enums.PTPStatus;
import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;

@Entity
@Data
public class PTP {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long ptpId;

    private Long loanAccountId;
    private Long agentId;           // ✅ required by frontend
    private Long customerId;        // ✅ required by frontend

    private Double promisedAmount;
    private LocalDate promisedDate; // ✅ renamed from promiseDate
    private String channel;         // ✅ required by frontend (CALL/SMS/EMAIL/VISIT)
    private String promisedBy;

    @Enumerated(EnumType.STRING)
    private PTPStatus status;
}
