package com.capspay.service.system.impl;

import com.capspay.dao.system.ZipCodesDao;
import com.capspay.dto.system.ZipCodesDto;
import com.capspay.model.system.ZipCodes;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.ZipCodesService;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service(value = "zipCodesService")
@Transactional
public class ZipCodesServiceImpl extends ConcurrencyControllServiceUtility implements ZipCodesService {

    @Autowired
    private ZipCodesDao zipCodesDao;

    @Override
    public List<ZipCodesDto> getZipCodesList(Integer locationId) throws Exception {
        try {
            List<ZipCodesDto> zipCodesList = zipCodesDao.getZipCodesList(locationId);
            return zipCodesList;
        } catch (Exception e) {
            throw e;
        }
    }

    @Override
    public ZipCodesDto saveOrUpdateZipCodes(ZipCodesDto zipCodesDto) throws Exception {
        try {
            ZipCodes zipCode = new ZipCodes();
            if (CommonUtil.nullCheck(zipCodesDto.getZipCodeId()) > 0) {
                zipCode = getEntityById(ZipCodes.class, zipCodesDto.getZipCodeId());
                checkConcurrencyControl(zipCode.getUpdateCount(), zipCodesDto.getUpdateCount());
            } else {
                String existingLocation = zipCodesDao.checkExistingZipCode(zipCodesDto.getZipCode());
                if (!existingLocation.isEmpty()) {
                    throw new Exception("Zip code already exists for this state - " + existingLocation);
                }
            }
            BeanUtils.copyProperties(zipCodesDto, zipCode);
            if (CommonUtil.nullCheck(zipCode.getZipCodeId()) > 0) {
                zipCode.setUpdateUser(zipCodesDto.getUpdateUser());
                zipCode.setUpdateDatetime(new Date());
                zipCode.setUpdateCount(CommonUtil.nullCheck(zipCodesDto.getUpdateCount()) + 1);
            } else {
                zipCode.setCreatedUser(zipCodesDto.getUpdateUser());
                zipCode.setCreateDatetime(new Date());
                zipCode.setUpdateCount(0);
                zipCode.setUpdateUser(null);
            }
            zipCode.setDeleted(CommonUtil.nullCheck(zipCodesDto.getDeleted()));
            zipCode = this.zipCodesDao.saveOrUpdateZipCodes(zipCode);
            BeanUtils.copyProperties(zipCode, zipCodesDto);
            return zipCodesDto;
        } catch (Exception e) {
            throw e;
        }
    }
}
