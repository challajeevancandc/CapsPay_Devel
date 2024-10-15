package com.capspay.dao.system;

import com.capspay.dto.system.ZipCodesDto;
import com.capspay.model.system.ZipCodes;

import java.util.List;

public interface ZipCodesDao {

    List<ZipCodesDto> getZipCodesList(Integer locationId);
    ZipCodes saveOrUpdateZipCodes(ZipCodes zipCode);
    String checkExistingZipCode (String zipCode);
}
