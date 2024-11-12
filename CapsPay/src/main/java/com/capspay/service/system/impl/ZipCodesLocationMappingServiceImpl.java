package com.capspay.service.system.impl;

import com.capspay.dao.system.ZipCodesLocationMappingDao;
import com.capspay.dto.system.ZipCodesLocationMappingDto;
import com.capspay.model.system.ZipCodes;
import com.capspay.model.system.ZipCodesLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.ZipCodesLocationMappingService;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service(value = "zipCodesService")
@Transactional
public class ZipCodesLocationMappingServiceImpl extends ConcurrencyControllServiceUtility implements ZipCodesLocationMappingService {

    @Autowired
    private ZipCodesLocationMappingDao zipCodesLocationMappingDao;

    @Override
    public List<ZipCodesLocationMappingDto> getZipCodesLocationList(Integer locationId) throws Exception {
        try {
            List<ZipCodesLocationMappingDto> zipCodesLocationList = zipCodesLocationMappingDao.getZipCodesLocationList(locationId);
            return zipCodesLocationList;
        } catch (Exception e) {
            throw e;
        }
    }

    @Override
    public ZipCodesLocationMappingDto saveOrUpdateZipCodesLocation(ZipCodesLocationMappingDto zipCodesLocationMappingDto) throws Exception {
        try {
            ZipCodesLocation zipCodesLocation = new ZipCodesLocation();
            if (CommonUtil.nullCheck(zipCodesLocationMappingDto.getZipCodesLocationId()) > 0) {
                zipCodesLocation = getEntityById(ZipCodesLocation.class, zipCodesLocationMappingDto.getZipCodesLocationId());
                checkConcurrencyControl(zipCodesLocation.getUpdateCount(), zipCodesLocationMappingDto.getUpdateCount());
            } else {
                Integer existingZipCodeId = zipCodesLocationMappingDao.checkExistingZipCodeId(zipCodesLocationMappingDto.getZipCode());
                if (existingZipCodeId > 0) {
                    zipCodesLocationMappingDto.setZipCodeId(existingZipCodeId);
                } else {
                    ZipCodes zipCodes = new ZipCodes();
                    zipCodes.setZipCode(zipCodesLocationMappingDto.getZipCode());
                    zipCodes.setCreatedUser(zipCodesLocationMappingDto.getUpdateUser());
                    zipCodes.setCreateDatetime(new Date());
                    zipCodes.setDeleted(0);
                    zipCodes = zipCodesLocationMappingDao.saveOrUpdateZipCodes(zipCodes);
                    zipCodesLocationMappingDto.setZipCodeId(zipCodes.getZipCodeId());
                }
            }
            BeanUtils.copyProperties(zipCodesLocationMappingDto, zipCodesLocation);
            if (CommonUtil.nullCheck(zipCodesLocation.getZipCodesLocationId()) > 0) {
                zipCodesLocation.setUpdateUser(zipCodesLocationMappingDto.getUpdateUser());
                zipCodesLocation.setUpdateDatetime(new Date());
                zipCodesLocation.setUpdateCount(CommonUtil.nullCheck(zipCodesLocationMappingDto.getUpdateCount()) + 1);
            } else {
                zipCodesLocation.setCreatedUser(zipCodesLocationMappingDto.getUpdateUser());
                zipCodesLocation.setCreateDatetime(new Date());
                zipCodesLocation.setUpdateCount(0);
                zipCodesLocation.setUpdateUser(null);
            }
            zipCodesLocation.setDeleted(CommonUtil.nullCheck(zipCodesLocationMappingDto.getDeleted()));
            zipCodesLocation = this.zipCodesLocationMappingDao.saveOrUpdateZipCodesLocation(zipCodesLocation);
            BeanUtils.copyProperties(zipCodesLocation, zipCodesLocationMappingDto);
            return zipCodesLocationMappingDto;
        } catch (Exception e) {
            throw e;
        }
    }
}
