package com.capspay.service.system;

import com.capspay.dto.system.ZipCodesDto;

import java.util.List;

public interface ZipCodesService {

    List<ZipCodesDto> getZipCodesList(Integer locationId) throws Exception;

    ZipCodesDto saveOrUpdateZipCodes(ZipCodesDto zipCodesDto) throws Exception;
}