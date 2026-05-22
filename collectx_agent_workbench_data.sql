-- =============================================================
--  CollectX — Agent Workbench Sample Data
--  Run each USE block in MySQL Workbench one section at a time
--  Loan IDs 29 & 30 already exist — we add 31-35 + fill all sub-tables
-- =============================================================


-- ═══════════════════════════════════════════════════════════════
--  1.  customer_db  (customers referenced by loans & PTPs)
-- ═══════════════════════════════════════════════════════════════
USE customer_db;

INSERT IGNORE INTO customers
  (customer_id, name, email, phone, address, city, state, pin_code,
   date_of_birth, status, consent_sms, consent_email, consent_call,
   created_at, updated_at)
VALUES
  (1, 'Arjun Mehta',      'arjun.mehta@email.com',      '9876543210', '12 MG Road',       'Mumbai',    'Maharashtra', '400001', '1985-04-15', 'ACTIVE',      1, 1, 1, NOW(), NOW()),
  (2, 'Priya Sharma',     'priya.sharma@email.com',     '9876543211', '45 Anna Nagar',    'Chennai',   'Tamil Nadu',  '600040', '1990-07-22', 'ACTIVE',      1, 1, 1, NOW(), NOW()),
  (3, 'Rohit Verma',      'rohit.verma@email.com',      '9876543212', '78 Sector 21',     'Noida',     'UP',          '201301', '1982-11-03', 'ACTIVE',      1, 0, 1, NOW(), NOW()),
  (4, 'Sunita Patel',     'sunita.patel@email.com',     '9876543213', '23 Paldi Area',    'Ahmedabad', 'Gujarat',     '380007', '1978-03-18', 'INACTIVE',    0, 0, 1, NOW(), NOW()),
  (5, 'Vikram Singh',     'vikram.singh@email.com',     '9876543214', '56 Koramangala',   'Bengaluru', 'Karnataka',   '560034', '1995-09-30', 'ACTIVE',      1, 1, 1, NOW(), NOW()),
  (6, 'Kavya Nair',       'kavya.nair@email.com',       '9876543215', '33 Vashi Sector',  'Navi Mumbai','Maharashtra','400703', '1992-06-10', 'ACTIVE',      1, 1, 1, NOW(), NOW()),
  (7, 'Deepak Joshi',     'deepak.joshi@email.com',     '9876543216', '88 Civil Lines',   'Jaipur',    'Rajasthan',   '302006', '1980-12-25', 'ACTIVE',      1, 1, 0, NOW(), NOW());


-- ═══════════════════════════════════════════════════════════════
--  2.  portfolio_db  (loans 29–35 that appear in workbench)
-- ═══════════════════════════════════════════════════════════════
USE portfolio_db;

-- Loans (matching the L29, L30 in your screenshot + 5 more)
INSERT IGNORE INTO loan_ref
  (loan_account_id, customer_id, product, principal_o_s, interest_o_s,
   dpd, bucket, last_payment_date, region, status)
VALUES
  (29, 1, 'Home Loan',      850000.00,  62000.00,  15,  '0-30',  '2026-04-30', 'West',  'Active'),
  (30, 2, 'Personal Loan',  120000.00,  18000.00,  45,  '31-60', '2026-03-15', 'South', 'Delinquent'),
  (31, 3, 'Auto Loan',      320000.00,  41000.00,  72,  '61-90', '2026-02-20', 'North', 'Delinquent'),
  (32, 4, 'Business Loan',  540000.00,  87000.00,  105, '90+',   '2025-12-10', 'West',  'Delinquent'),
  (33, 5, 'Gold Loan',       45000.00,   6500.00,   8,  '0-30',  '2026-05-01', 'South', 'Active'),
  (34, 6, 'Two-Wheeler Loan',90000.00,  12000.00,  58,  '31-60', '2026-03-20', 'West',  'Delinquent'),
  (35, 7, 'Education Loan', 250000.00,  35000.00,  88,  '61-90', '2026-01-15', 'North', 'Delinquent');

-- Risk scores for each loan
INSERT IGNORE INTO risk_ref
  (loan_account_id, bureau_score, internal_score, risk_band, as_of_date)
VALUES
  (29, 720, 75, 'LOW',  '2026-05-01'),
  (30, 610, 52, 'MED',  '2026-05-01'),
  (31, 540, 38, 'HIGH', '2026-05-01'),
  (32, 480, 22, 'HIGH', '2026-05-01'),
  (33, 780, 88, 'LOW',  '2026-05-01'),
  (34, 595, 48, 'MED',  '2026-05-01'),
  (35, 510, 32, 'HIGH', '2026-05-01');

-- Delinquency stages for overdue loans
INSERT INTO delinquency_stage (loan_account_id, bucket, stage_date, reason_code) VALUES
  (30, '31-60', '2026-03-20', 'PAYMENT_MISSED'),
  (31, '61-90', '2026-02-25', 'PAYMENT_MISSED'),
  (32, '90+',   '2025-12-15', 'DEFAULT'),
  (34, '31-60', '2026-03-25', 'PAYMENT_MISSED'),
  (35, '61-90', '2026-01-20', 'PAYMENT_MISSED');


-- ═══════════════════════════════════════════════════════════════
--  3.  strategy_db  (queues + assignments — the "My Cases" list)
-- ═══════════════════════════════════════════════════════════════
USE strategy_db;

-- Queues (Q-1 through Q-4 matching the screenshot)
INSERT IGNORE INTO queue
  (queue_id, name, bucket_scope, risk_band, territory, capacity, status)
VALUES
  (1, 'Early Bucket West',    '0-30',  'LOW',  'West',  50, 'ACTIVE'),
  (2, 'Mid Bucket South',     '31-60', 'MED',  'South', 40, 'ACTIVE'),
  (3, 'High Risk North',      '61-90', 'HIGH', 'North', 30, 'ACTIVE'),
  (4, 'NPA Recovery West',    '90+',   'HIGH', 'West',  20, 'ACTIVE');

-- Strategy Rules
INSERT IGNORE INTO strategy_rule
  (name, bucket, risk_band, priority, status)
VALUES
  ('Early Warning - Low Risk',    '0-30',  'LOW',  1, 'ACTIVE'),
  ('Mid Delinquency - Med Risk',  '31-60', 'MED',  2, 'ACTIVE'),
  ('Late Bucket - High Risk',     '61-90', 'HIGH', 3, 'ACTIVE'),
  ('NPA Track - Critical',        '90+',   'HIGH', 4, 'ACTIVE');

-- Assignments (loans 29-35 assigned to agents)
-- NOTE: agent_id matches IAM user IDs seeded by DataSeeder
--       agentId 3 = agent@collectx.com, but screenshot shows Agent 2 & 8
--       Use whatever agent IDs exist in your iam_db.user table
INSERT IGNORE INTO assignment
  (loan_account_id, agent_id, queue_id, assigned_date, status)
VALUES
  (29, 2, 4, '2026-05-18', 'OPEN'),   -- already in your DB (L29)
  (30, 8, 1, '2026-05-18', 'OPEN'),   -- already in your DB (L30)
  (31, 3, 3, '2026-05-15', 'OPEN'),
  (32, 3, 4, '2026-05-10', 'OPEN'),
  (33, 3, 1, '2026-05-17', 'OPEN'),
  (34, 2, 2, '2026-05-12', 'OPEN'),
  (35, 8, 3, '2026-05-08', 'OPEN');


-- ═══════════════════════════════════════════════════════════════
--  4.  agent_db  (Notes, Tasks, Cases, Hardship — the right panel)
-- ═══════════════════════════════════════════════════════════════
USE agent_db;

-- ── Collection Cases ──────────────────────────────────────────
INSERT INTO collection_case
  (loan_account_id, opened_date, case_type, priority, status)
VALUES
  (29, '2026-05-10', 'DELINQUENCY', 'LOW',  'OPEN'),
  (30, '2026-05-08', 'DELINQUENCY', 'MED',  'IN_PROGRESS'),
  (31, '2026-05-05', 'DISPUTE',     'HIGH', 'OPEN'),
  (31, '2026-05-06', 'HARDSHIP',    'MED',  'IN_PROGRESS'),
  (32, '2026-04-20', 'DELINQUENCY', 'HIGH', 'IN_PROGRESS'),
  (33, '2026-05-17', 'DELINQUENCY', 'LOW',  'OPEN'),
  (34, '2026-05-12', 'DISPUTE',     'MED',  'OPEN'),
  (35, '2026-05-01', 'DELINQUENCY', 'HIGH', 'IN_PROGRESS');

-- ── Case Notes ────────────────────────────────────────────────
INSERT INTO case_note
  (loan_account_id, agent_id, note, note_type, created_at)
VALUES
  (29, 2,  'Customer contacted. Promises to pay by end of month.',                'FOLLOWUP',   '2026-05-10 10:30:00'),
  (29, 2,  'Called 3 times — no answer. Left voicemail.',                         'GENERAL',    '2026-05-12 14:15:00'),
  (30, 8,  'Customer disputes the interest amount. Escalated to supervisor.',     'ESCALATION', '2026-05-08 09:00:00'),
  (30, 8,  'PTP received for ₹18,000 by 25th May.',                              'PAYMENT',    '2026-05-11 11:45:00'),
  (31, 3,  'Customer lost job. Raised hardship flag.',                            'GENERAL',    '2026-05-05 16:00:00'),
  (31, 3,  'Legal team notified of potential civil suit.',                        'LEGAL',      '2026-05-07 13:20:00'),
  (32, 3,  'NPA account. Written off approval in progress.',                     'GENERAL',    '2026-04-21 10:00:00'),
  (34, 2,  'Dispute raised on duplicate EMI charge. Verification pending.',      'ESCALATION', '2026-05-12 15:30:00'),
  (35, 8,  'Education loan moratorium requested by customer.',                   'FOLLOWUP',   '2026-05-02 09:45:00');

-- ── Follow-up Tasks ───────────────────────────────────────────
INSERT INTO follow_up_task
  (loan_account_id, agent_id, due_date, task_type, priority, status)
VALUES
  (29, 2, '2026-05-20', 'CALL',      'MED',  'OPEN'),
  (29, 2, '2026-05-25', 'PTP_CHECK', 'HIGH', 'OPEN'),
  (30, 8, '2026-05-19', 'CALL',      'HIGH', 'OPEN'),
  (30, 8, '2026-05-22', 'DOCS',      'MED',  'OPEN'),
  (31, 3, '2026-05-21', 'VISIT',     'HIGH', 'OPEN'),
  (31, 3, '2026-05-18', 'CALL',      'MED',  'DONE'),
  (32, 3, '2026-05-10', 'VISIT',     'HIGH', 'OVERDUE'),
  (32, 3, '2026-05-15', 'DOCS',      'HIGH', 'OVERDUE'),
  (33, 3, '2026-05-23', 'CALL',      'LOW',  'OPEN'),
  (34, 2, '2026-05-20', 'DOCS',      'MED',  'OPEN'),
  (35, 8, '2026-05-22', 'PTP_CHECK', 'HIGH', 'OPEN');

-- ── Hardship Flags ────────────────────────────────────────────
INSERT INTO hardship_flag
  (loan_account_id, reason, start_date, end_date, status)
VALUES
  (31, 'JOBLOSS',  '2026-04-01', NULL,         'ACTIVE'),
  (32, 'MEDICAL',  '2026-02-15', '2026-05-15', 'INACTIVE'),
  (35, 'MEDICAL',  '2026-03-01', NULL,         'ACTIVE'),
  (30, 'CALAMITY', '2026-04-20', NULL,         'ACTIVE');


-- ═══════════════════════════════════════════════════════════════
--  5.  payment_db  (PTPs shown in the PTPs tab)
-- ═══════════════════════════════════════════════════════════════
USE payment_db;

-- PTPs (Promise to Pay)
INSERT INTO ptp
  (loan_account_id, agent_id, customer_id, promised_amount, promised_date,
   channel, promised_by, status)
VALUES
  (29, 2, 1, 25000.00, '2026-05-25', 'CALL',  'Arjun Mehta',  'OPEN'),
  (30, 8, 2, 18000.00, '2026-05-22', 'SMS',   'Priya Sharma', 'OPEN'),
  (30, 8, 2, 12000.00, '2026-04-30', 'CALL',  'Priya Sharma', 'BROKEN'),
  (31, 3, 3, 40000.00, '2026-05-28', 'EMAIL', 'Rohit Verma',  'OPEN'),
  (32, 3, 4, 50000.00, '2026-04-15', 'CALL',  'Sunita Patel', 'BROKEN'),
  (33, 3, 5,  8000.00, '2026-05-20', 'CALL',  'Vikram Singh', 'OPEN'),
  (34, 2, 6, 15000.00, '2026-05-26', 'SMS',   'Kavya Nair',   'OPEN'),
  (35, 8, 7, 30000.00, '2026-05-30', 'EMAIL', 'Deepak Joshi', 'OPEN');

-- Payments already made
INSERT INTO payment_ref
  (loan_account_id, agent_id, customer_id, amount, payment_date,
   payment_mode, reference_number, status)
VALUES
  (29, 2, 1, 10000.00, '2026-04-30', 'UPI',      'UPI20260430001', 'POSTED'),
  (30, 8, 2,  8500.00, '2026-03-15', 'CASH',     'CASH20260315002','POSTED'),
  (33, 3, 5,  5000.00, '2026-05-01', 'TRANSFER', 'TRF20260501003', 'POSTED'),
  (31, 3, 3, 15000.00, '2026-02-20', 'CHEQUE',   'CHQ20260220004', 'POSTED'),
  (34, 2, 6,  7000.00, '2026-03-20', 'UPI',      'UPI20260320005', 'POSTED');


-- ═══════════════════════════════════════════════════════════════
--  6.  dunning_db  (Consent & Contact history)
-- ═══════════════════════════════════════════════════════════════
USE dunning_db;

-- Contact Policies (one per bucket — needed for dunning engine)
INSERT IGNORE INTO contact_policy
  (bucket, max_attempts_per_day, min_gap_minutes, preferred_channels, do_not_call_flag)
VALUES
  ('0-30',  3, 120, 'CALL,SMS',       'NO'),
  ('31-60', 4,  90, 'CALL,SMS,EMAIL', 'NO'),
  ('61-90', 5,  60, 'CALL,EMAIL',     'NO'),
  ('90+',   2, 180, 'CALL',           'NO');

-- Customer Consent Preferences
INSERT INTO consent_pref (customer_id, channel, status, updated_date) VALUES
  (1, 'CALL',  'ALLOWED', '2026-05-01'),
  (1, 'SMS',   'ALLOWED', '2026-05-01'),
  (1, 'EMAIL', 'ALLOWED', '2026-05-01'),
  (2, 'CALL',  'ALLOWED', '2026-05-01'),
  (2, 'SMS',   'ALLOWED', '2026-05-01'),
  (2, 'EMAIL', 'OPTOUT',  '2026-04-20'),
  (3, 'CALL',  'ALLOWED', '2026-05-01'),
  (3, 'SMS',   'OPTOUT',  '2026-03-15'),
  (3, 'EMAIL', 'ALLOWED', '2026-05-01'),
  (4, 'CALL',  'OPTOUT',  '2026-01-10'),
  (4, 'SMS',   'OPTOUT',  '2026-01-10'),
  (5, 'CALL',  'ALLOWED', '2026-05-01'),
  (5, 'SMS',   'ALLOWED', '2026-05-01'),
  (6, 'CALL',  'ALLOWED', '2026-05-01'),
  (7, 'CALL',  'ALLOWED', '2026-05-01'),
  (7, 'EMAIL', 'ALLOWED', '2026-05-01');

-- Contact Attempts (call history)
INSERT INTO contact_attempt
  (loan_account_id, agent_id, channel, attempt_time, outcome, notes)
VALUES
  (29, 2, 'CALL',  '2026-05-10 10:00:00', 'CONNECTED',  'Customer agreed to pay by month end'),
  (29, 2, 'SMS',   '2026-05-12 09:30:00', 'CONNECTED',  'Reminder SMS sent'),
  (30, 8, 'CALL',  '2026-05-08 11:00:00', 'CONNECTED',  'Dispute raised by customer'),
  (30, 8, 'CALL',  '2026-05-09 15:00:00', 'NO_ANSWER',  'No response after 3 rings'),
  (30, 8, 'EMAIL', '2026-05-10 09:00:00', 'CONNECTED',  'Email sent with statement copy'),
  (31, 3, 'CALL',  '2026-05-05 14:00:00', 'CONNECTED',  'Customer informed about job loss'),
  (31, 3, 'CALL',  '2026-05-07 10:00:00', 'REFUSED',    'Customer declined to discuss'),
  (32, 3, 'CALL',  '2026-04-21 11:00:00', 'CONNECTED',  'Account under NPA review'),
  (32, 3, 'VISIT', '2026-04-25 16:00:00', 'REFUSED',    'Customer not available at home'),
  (34, 2, 'CALL',  '2026-05-12 13:00:00', 'CONNECTED',  'Dispute on EMI reported'),
  (35, 8, 'EMAIL', '2026-05-02 08:30:00', 'CONNECTED',  'Moratorium request acknowledged');


-- ═══════════════════════════════════════════════════════════════
--  7.  notification_db  (Bell icon & Notifications page)
-- ═══════════════════════════════════════════════════════════════
USE notification_db;

INSERT INTO notification
  (customer_id, loan_account_id, message, channel, notification_type, status, sent_at)
VALUES
  (2, 30, 'Your EMI of ₹18,000 is overdue by 45 days. Please pay immediately.',              'SMS',   'REMINDER', 'UNREAD', '2026-05-15 09:00:00'),
  (3, 31, 'Your loan account has been escalated. A field agent will visit.',                  'EMAIL', 'ALERT',    'UNREAD', '2026-05-14 11:00:00'),
  (4, 32, 'Your account has been classified as NPA. Contact us urgently.',                    'CALL',  'LEGAL',    'UNREAD', '2026-05-10 10:00:00'),
  (1, 29, 'PTP reminder: Your promised payment of ₹25,000 is due on 25th May.',              'SMS',   'PTP',      'UNREAD', '2026-05-18 08:30:00'),
  (5, 33, 'Payment of ₹5,000 received successfully. Thank you!',                             'EMAIL', 'PAYMENT',  'READ',   '2026-05-01 14:00:00'),
  (6, 34, 'Dispute for loan #34 is under review. Expected resolution in 5 working days.',    'EMAIL', 'ALERT',    'UNREAD', '2026-05-13 10:30:00'),
  (7, 35, 'Your moratorium request for loan #35 has been received and is being processed.',  'EMAIL', 'SYSTEM',   'READ',   '2026-05-03 09:00:00'),
  (2, 30, 'Your dispute has been acknowledged. A resolution will be provided within 7 days.','INAPP', 'GENERAL',  'READ',   '2026-05-09 16:00:00'),
  (3, 31, 'Hardship flag raised on your account. EMI relief options available.',             'SMS',   'ALERT',    'UNREAD', '2026-05-06 10:00:00'),
  (1, 29, 'Your account is in good standing. Keep up the timely payments!',                  'INAPP', 'GENERAL',  'READ',   '2026-05-05 12:00:00');


-- ═══════════════════════════════════════════════════════════════
--  8.  legal_db  (Legal & Write-Off page)
-- ═══════════════════════════════════════════════════════════════
USE legal_db;

-- Legal Actions
INSERT INTO legal_action
  (loan_account_id, customer_id, case_number, court_name, action_type,
   filed_date, status, notes)
VALUES
  (32, 4, 'CASE/2026/001', 'Mumbai District Court',   'CIVIL_SUIT',   '2026-04-01', 'HEARING',     'NPA account. Civil suit filed for recovery.'),
  (31, 3, 'CASE/2026/002', 'Noida Civil Court',        'NOTICE',       '2026-05-01', 'NOTICE_SENT', 'Legal notice issued to defaulting customer.'),
  (35, 7, 'CASE/2026/003', 'Jaipur District Court',    'SUMMONS',      '2026-05-05', 'OPEN',        'Summons issued for non-payment of education loan.'),
  (30, 2, 'CASE/2026/004', 'Chennai Arbitration Centre','ARBITRATION', '2026-05-10', 'OPEN',        'Dispute resolution via arbitration.');

-- Write-Offs
INSERT INTO write_off
  (loan_account_id, customer_id, write_off_amount, reason, approved_by, status)
VALUES
  (32, 4, 627000.00, 'NPA — Customer bankrupt, no recovery possible',    'Riya Sharma',  'PENDING'),
  (35, 7, 285000.00, 'Education loan — customer absconded, NPA 180 DPD', 'Riya Sharma',  'DRAFT');

-- Recovery entries
INSERT INTO recovery
  (loan_account_id, customer_id, recovered_amount, recovery_type,
   recovery_date, notes, status)
VALUES
  (32, 4, 50000.00,  'AUCTION',     '2026-04-15', 'Partial recovery from vehicle auction',   'COMPLETED'),
  (31, 3, 15000.00,  'CASH',        '2026-02-20', 'Customer paid partial outstanding',        'COMPLETED'),
  (30, 2,  8500.00,  'CASH',        '2026-03-15', 'Received at branch counter',               'COMPLETED'),
  (35, 7, 25000.00,  'COURT_ORDER', '2026-05-10', 'Court directed partial payment',           'PENDING');


-- ═══════════════════════════════════════════════════════════════
--  9.  reporting_db  (Reporting & Dashboard charts)
-- ═══════════════════════════════════════════════════════════════
USE reporting_db;

-- Collections Reports (last 6 months — shown in dashboard bar chart)
INSERT INTO collections_report
  (scope, cash_collected, ptp_kept_pct, cure_rate, roll_rate,
   collection_efficiency, generated_date)
VALUES
  ('GLOBAL', 980000.00,  72.5, 18.3, 12.1, 68.4, '2025-12-31'),
  ('GLOBAL', 1120000.00, 74.8, 20.1, 11.5, 71.2, '2026-01-31'),
  ('GLOBAL', 1050000.00, 71.2, 19.5, 13.2, 69.8, '2026-02-28'),
  ('GLOBAL', 1340000.00, 78.6, 22.4, 10.8, 75.1, '2026-03-31'),
  ('GLOBAL', 1280000.00, 76.3, 21.0, 11.9, 73.5, '2026-04-30'),
  ('GLOBAL', 1450000.00, 80.2, 24.6,  9.5, 78.9, '2026-05-18');

-- Agent Performance (for reporting module)
INSERT INTO agent_performance
  (agent_id, period, accounts_worked, contacts_made, ptps_booked, ptp_kept, amount_collected)
VALUES
  (2, 'WEEKLY',  18, 42, 9, 7,  125000.00),
  (3, 'WEEKLY',  22, 55, 12, 9, 198000.00),
  (8, 'WEEKLY',  15, 38, 8, 6,  112000.00),
  (2, 'MONTHLY', 74, 168, 38, 28, 520000.00),
  (3, 'MONTHLY', 89, 215, 49, 37, 780000.00),
  (8, 'MONTHLY', 61, 145, 32, 24, 440000.00);


-- ═══════════════════════════════════════════════════════════════
--  10. field_db  (Field Collections page)
-- ═══════════════════════════════════════════════════════════════
USE field_db;

-- Agencies
INSERT IGNORE INTO agency (agency_id, name, territory, commission_pct, status) VALUES
  (1, 'Swift Recovery Pvt Ltd',   'West',  8.5, 'EMPANELED'),
  (2, 'NorthStar Collections',    'North', 7.0, 'EMPANELED'),
  (3, 'Chennai Recovery Agency',  'South', 9.0, 'EMPANELED'),
  (4, 'FastTrack Recoveries',     'West',  6.5, 'SUSPENDED');

-- Field Visits
INSERT INTO field_visit
  (loan_account_id, agent_id, customer_id, visit_date, outcome, visit_type, notes, address)
VALUES
  (31, 5, 3, '2026-05-21', NULL,              'SCHEDULED', 'Scheduled visit for overdue loan',          '78 Sector 21, Noida'),
  (32, 5, 4, '2026-05-15', 'REFUSED',         'COMPLETED', 'Customer refused to open door',             '23 Paldi Area, Ahmedabad'),
  (35, 5, 7, '2026-05-10', 'PTP_GIVEN',       'COMPLETED', 'Customer promised ₹30,000 by 30th May',    '88 Civil Lines, Jaipur'),
  (30, 5, 2, '2026-05-12', 'PARTIAL_PAYMENT', 'COMPLETED', 'Collected ₹5,000 cash on site',            '45 Anna Nagar, Chennai'),
  (34, 5, 6, '2026-05-19', NULL,              'SCHEDULED', 'Follow-up visit for dispute verification',  '33 Vashi Sector, Navi Mumbai'),
  (31, 5, 3, '2026-05-07', 'NOT_HOME',        'COMPLETED', 'Customer not found at address',             '78 Sector 21, Noida');

-- Agency Placements (accounts placed with agencies)
INSERT INTO agency_placement
  (loan_account_id, agency_id, agency_name, placement_date, outstanding_amount, status)
VALUES
  (32, 1, 'Swift Recovery Pvt Ltd',  '2026-04-01', 627000.00, 'ACTIVE'),
  (35, 2, 'NorthStar Collections',   '2026-05-01', 285000.00, 'ACTIVE'),
  (31, 3, 'Chennai Recovery Agency', '2026-04-15', 361000.00, 'ACTIVE');

-- Repossessions
INSERT INTO repossession
  (loan_account_id, agent_id, asset_description, repossessed_date, estimated_value, status)
VALUES
  (32, 5, 'Maruti Swift 2019 (MH-12-AB-1234)',    '2026-04-10', 480000.00, 'AUCTIONED'),
  (31, 5, 'Honda Activa 2021 (UP-16-XZ-5678)',    '2026-05-05', 65000.00,  'SEIZED'),
  (35, 5, 'Laptop + Study Material (collateral)', '2026-05-08', 45000.00,  'STORED');


-- ═══════════════════════════════════════════════════════════════
--  DONE! Refresh the CollectX app to see data in all modules.
-- ═══════════════════════════════════════════════════════════════
