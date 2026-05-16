package com.collectx.legal.controller;

import com.collectx.legal.dto.*;
import com.collectx.legal.service.LegalService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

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
