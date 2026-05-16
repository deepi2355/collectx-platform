package com.collectx.payment.entity;

import com.collectx.payment.enums.PaymentStatus;
import jakarta.persistence.*;
import lombok.Data;

import java.time.LocalDate;

@Entity
@Data
public class PaymentRef {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long paymentId;          // ✅ renamed from paymentRefId

    private Long loanAccountId;
    private Long agentId;            // ✅ required by frontend
    private Long customerId;         // ✅ required by frontend

    private Double amount;
    private LocalDate paymentDate;   // ✅ renamed from paidDate
    private String paymentMode;      // ✅ renamed from mode (String: CASH/CHEQUE/UPI/NEFT/RTGS)
    private String referenceNumber;  // ✅ renamed from referenceNo

    @Enumerated(EnumType.STRING)
    private PaymentStatus status;
}
