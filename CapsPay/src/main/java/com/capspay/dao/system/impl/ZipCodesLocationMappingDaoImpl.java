package com.capspay.dao.system.impl;

import com.capspay.dao.system.ZipCodesLocationMappingDao;
import com.capspay.dto.system.ZipCodesLocationMappingDto;
import com.capspay.model.system.ZipCodes;
import com.capspay.model.system.ZipCodesLocation;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.List;

@Repository
public class ZipCodesLocationMappingDaoImpl implements ZipCodesLocationMappingDao {

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
    public List<ZipCodesLocationMappingDto> getZipCodesLocationList(Integer locationId) {
        List<ZipCodesLocationMappingDto> zipCodesLocationList = this.sessionTemplate.selectList("zipCodesLocationMappingSqlMap.getZipCodesList", locationId);
        return zipCodesLocationList;
    }

    @Override
    public ZipCodesLocation saveOrUpdateZipCodesLocation(ZipCodesLocation zipCode) {
        zipCode = entityManager.merge(zipCode);
        return zipCode;
    }

    @Override
    public Integer checkExistingZipCodeId (String zipCode) {
        Integer existingLocation = this.sessionTemplate.selectOne("zipCodesLocationMappingSqlMap.checkExistingZipCodeId", zipCode);
        return CommonUtil.nullCheck(existingLocation);
    }

    @Override
    public ZipCodes saveOrUpdateZipCodes(ZipCodes zipCodes) {
        zipCodes = entityManager.merge(zipCodes);
        return zipCodes;
    }
}
