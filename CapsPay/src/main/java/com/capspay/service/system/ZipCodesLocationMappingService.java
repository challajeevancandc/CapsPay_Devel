package com.capspay.service.system;

import com.capspay.dto.system.ZipCodesLocationMappingDto;

import java.util.List;

public interface ZipCodesLocationMappingService {

    List<ZipCodesLocationMappingDto> getZipCodesLocationList(Integer locationId) throws Exception;

    ZipCodesLocationMappingDto saveOrUpdateZipCodesLocation(ZipCodesLocationMappingDto zipCodesDto) throws Exception;
}