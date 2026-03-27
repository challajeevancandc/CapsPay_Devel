package com.capspay.dao.eor.impl;

import com.capspay.dao.eor.EorEmployeeMappingErrorsAuditDao;
import com.capspay.model.eor.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.*;

@Repository
public class EorEmployeeMappingErrorsAuditDaoImpl implements EorEmployeeMappingErrorsAuditDao {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeMappingErrorsAuditDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Override
    public EorEmployeeMappingErrorsAudit getEorEmployeeMappingErrorsAuditById(Integer eorEmployeeMappingErrorAuditId) {
        return entityManager.find(EorEmployeeMappingErrorsAudit.class, eorEmployeeMappingErrorAuditId);
    }

    @Override
    public EorEmployeeMappingErrorsAudit saveOrUpdateEorEmployeeMappingAudit(EorEmployeeMappingErrorsAudit eorEmployeeMappingErrorsAudit) {
		logger.info("EorEmployeeMappingErrorsAuditDaoImpl -> saveOrUpdateEorEmployeeMappingAudit");
		Date now = new Date();

		if (eorEmployeeMappingErrorsAudit.getCreatedOn() == null) {
			eorEmployeeMappingErrorsAudit.setCreatedOn(now);
		}
		if (eorEmployeeMappingErrorsAudit.getDeleted() == null) {
			eorEmployeeMappingErrorsAudit.setDeleted(0);
		}
		if (eorEmployeeMappingErrorsAudit.getUpdatedOn() == null) {
			eorEmployeeMappingErrorsAudit.setUpdatedOn(now);
		}

		eorEmployeeMappingErrorsAudit = entityManager.merge(eorEmployeeMappingErrorsAudit);
		entityManager.flush();
		return eorEmployeeMappingErrorsAudit;
    }
}