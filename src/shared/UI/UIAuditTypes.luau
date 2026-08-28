--!strict

export type AuditSeverity = "PASS" | "WARN" | "FAIL" | "INFO"

export type AuditEntry = {
    Id: string,
    Severity: AuditSeverity,
    Title: string,
    Detail: string,
    Path: string?,
}

return {}
