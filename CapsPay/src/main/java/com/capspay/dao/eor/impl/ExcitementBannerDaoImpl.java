package com.capspay.dao.eor.impl;

import com.capspay.dao.eor.ExcitementBannerDao;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.eor.SystemStatusDto;
import com.capspay.model.eor.SystemStatus;
import com.capspay.model.system.WorkStatus;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.Collections;
import java.util.List;

@Repository
public class ExcitementBannerDaoImpl implements ExcitementBannerDao {

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public SystemStatusDto getExcitementBanner() throws Exception {
        return sessionTemplate.selectOne("excitementBannerSqlMap.getExcitementBanner");
    }

    @Override
    public List<ClientComboDto> getSubscribedClientList(Integer eorId) throws Exception {
        return sessionTemplate.selectList("excitementBannerSqlMap.getSubscribedClientList", eorId);
    }

    @Override
    public List<ClientComboDto> getUnSubscribedClientList(Integer eorId) throws Exception {
        return sessionTemplate.selectList("excitementBannerSqlMap.getUnSubscribedClientList", eorId);
    }

    @Override
    public SystemStatus updateExcitementBannerMessage(SystemStatus systemStatus) throws Exception {
        systemStatus = entityManager.merge(systemStatus);
        return systemStatus;
    }

    public void setEntityManager(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
        this.sessionTemplate = sessionTemplate;
    }
}
