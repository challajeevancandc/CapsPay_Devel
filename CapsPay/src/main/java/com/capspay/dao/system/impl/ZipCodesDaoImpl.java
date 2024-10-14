package com.capspay.dao.system.impl;

import com.capspay.dao.system.ZipCodesDao;
import com.capspay.dto.system.ZipCodesDto;
import com.capspay.model.system.ZipCodes;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.List;

@Repository
public class ZipCodesDaoImpl implements ZipCodesDao {

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public List<ZipCodesDto> getZipCodesList(Integer locationId) {
        List<ZipCodesDto> zipCodesList = this.sessionTemplate.selectList("zipCodesSqlMap.getZipCodesList", locationId);
        return zipCodesList;
    }

    @Override
    public ZipCodes saveOrUpdateZipCodes(ZipCodes zipCode) {
        zipCode = entityManager.merge(zipCode);
        return zipCode;
    }

    @Override
    public String checkExistingZipCode (String zipCode) {
        String existingLocation = this.sessionTemplate.selectOne("zipCodesSqlMap.checkExistingZipCode", zipCode);
        return existingLocation != null ? existingLocation : "";
    }
}
