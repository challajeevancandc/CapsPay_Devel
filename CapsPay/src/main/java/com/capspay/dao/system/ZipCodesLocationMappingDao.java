package com.capspay.dao.system;

import com.capspay.dto.system.ZipCodesLocationMappingDto;
import com.capspay.model.system.ZipCodes;
import com.capspay.model.system.ZipCodesLocation;

import java.util.List;

public interface ZipCodesLocationMappingDao {

    List<ZipCodesLocationMappingDto> getZipCodesLocationList(Integer locationId);
    ZipCodesLocation saveOrUpdateZipCodesLocation(ZipCodesLocation zipCode);
    Integer checkExistingZipCodeId (String zipCode);
    ZipCodes saveOrUpdateZipCodes(ZipCodes zipCodes);
}
