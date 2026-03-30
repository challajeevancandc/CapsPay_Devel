package com.capspay.dao.eor;

import com.capspay.model.eor.*;

public interface EorEmployeeMappingErrorsAuditDao {

	EorEmployeeMappingErrorsAudit getEorEmployeeMappingErrorsAuditById(Integer eorEmployeeMappingErrorAuditId);

	EorEmployeeMappingErrorsAudit saveOrUpdateEorEmployeeMappingAudit(EorEmployeeMappingErrorsAudit eorEmployeeMappingErrorsAudit);
}
