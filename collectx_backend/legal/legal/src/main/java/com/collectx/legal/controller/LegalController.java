package com.collectx.legal.controller;

import com.collectx.legal.dto.*;
import com.collectx.legal.service.LegalService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/legal")
@RequiredArgsConstructor
public class LegalController {

    private final LegalService service;

    // ── CREATE ────────────────────────────────────────────────────────────────

    @PreAuthorize("hasAnyRole('COMPLIANCE', 'ADMIN')")
    @PostMapping("/action")
    public LegalActionResponseDTO legal(@RequestBody LegalActionRequestDTO dto) {
        return service.createLegal(dto);
    }

    @PreAuthorize("hasRole('ADMIN')")
    @PostMapping("/writeoff")
    public WriteOffResponseDTO writeOff(@RequestBody WriteOffRequestDTO dto) {
        return service.writeOff(dto);
    }

    @PreAuthorize("hasAnyRole('RECOVERY', 'ADMIN')")
    @PostMapping("/recovery")
    public RecoveryResponseDTO recovery(@RequestBody RecoveryRequestDTO dto) {
        return service.recover(dto);
    }

    // ── PAYMENT AUTO-TRIGGER (called by Payment Service via Feign) ───────────
    @PreAuthorize("isAuthenticated()")
    @PostMapping("/on-payment")
    public void onPayment(@RequestBody Map<String, Object> body) {
        Long loanAccountId = Long.valueOf(body.get("loanAccountId").toString());
        Long customerId    = body.get("customerId") != null
                             ? Long.valueOf(body.get("customerId").toString()) : null;
        Double amount      = Double.valueOf(body.get("amount").toString());
        service.onPayment(loanAccountId, customerId, amount);
    }

    // ── UPDATE STATUS ─────────────────────────────────────────────────────────

    @PreAuthorize("hasAnyRole('COMPLIANCE', 'ADMIN', 'SUPERVISOR')")
    @PatchMapping("/action/{id}/status")
    public LegalActionResponseDTO updateLegalStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.updateLegalStatus(id, body.get("status"));
    }

    @PreAuthorize("hasRole('ADMIN')")
    @PatchMapping("/writeoff/{id}/status")
    public WriteOffResponseDTO updateWriteOffStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.updateWriteOffStatus(id, body.get("status"));
    }

    @PreAuthorize("hasAnyRole('RECOVERY', 'ADMIN')")
    @PatchMapping("/recovery/{id}/status")
    public RecoveryResponseDTO updateRecoveryStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        return service.updateRecoveryStatus(id, body.get("status"));
    }

    // ── GET ALL ───────────────────────────────────────────────────────────────

    @PreAuthorize("isAuthenticated()")
    @GetMapping("/actions")
    public List<LegalActionResponseDTO> getAllActions() {
        return service.getAllActions();
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'COMPLIANCE')")
    @GetMapping("/writeoffs")
    public List<WriteOffResponseDTO> getAllWriteOffs() {
        return service.getAllWriteOffs();
    }

    @PreAuthorize("hasAnyRole('ADMIN', 'RECOVERY', 'COMPLIANCE')")
    @GetMapping("/recoveries")
    public List<RecoveryResponseDTO> getAllRecoveries() {
        return service.getAllRecoveries();
    }
}
