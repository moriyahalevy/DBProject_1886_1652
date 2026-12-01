-- אינדקס 1 על תאריכי משמרות
CREATE INDEX idx_shift_date ON SHIFT(ShiftDate);

-- אינדקס 2 על סטטוס עובד
CREATE INDEX idx_employee_status ON EMPLOYEE(Status);

-- אינדקס 3 על תקופות שכר
CREATE INDEX idx_payroll_period ON PAYROLL(PayPeriodEnd);