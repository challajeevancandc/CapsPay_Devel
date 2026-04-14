package com.capspay.Kafka.service;

import com.capspay.dao.eor.EorEmployeeMappingErrorsAuditDao;
import com.capspay.model.eor.EorEmployeeMappingErrorsAudit;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
public class EorEmployeeMappingAuditPersistenceService {

    private final EorEmployeeMappingErrorsAuditDao auditDao;

    public EorEmployeeMappingAuditPersistenceService(EorEmployeeMappingErrorsAuditDao auditDao) {
        this.auditDao = auditDao;
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    public EorEmployeeMappingErrorsAudit saveAudit(EorEmployeeMappingErrorsAudit audit) {
        return auditDao.saveOrUpdateEorEmployeeMappingAudit(audit);
    }
}