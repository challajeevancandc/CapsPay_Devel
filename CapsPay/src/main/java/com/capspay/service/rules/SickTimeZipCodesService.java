package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.SickTimeZipCodesDto;

public interface SickTimeZipCodesService {

	public List<SickTimeZipCodesDto> getSickTimeZipCodesList(Integer sickRuleId) throws Exception;

	public SickTimeZipCodesDto saveOrUpdateSickTimeZipCodes(SickTimeZipCodesDto sickTimeZipCodesDto)throws Exception;

	public void bulkInsertZipCodes(List<SickTimeZipCodesDto> sickTimeZipCodesDtos, Integer sickRuleId)throws Exception;

	public List<SickTimeZipCodesDto> getZipCodesListByRule(Integer sickRuleId) throws Exception;

}
