package com.collectx.legal.repository;

import com.collectx.legal.entity.LegalAction;
import org.springframework.data.jpa.repository.JpaRepository;

public interface LegalRepository extends JpaRepository<LegalAction, Long> {}