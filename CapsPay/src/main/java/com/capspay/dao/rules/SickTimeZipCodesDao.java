package com.capspay.dao.rules;

import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.model.rules.SickTimeZipCodes;

import java.util.List;

public interface SickTimeZipCodesDao {

	public List<SickTimeZipCodesDto> getSickTimeZipCodesList(Integer sickRuleId) throws Exception;

	public SickTimeZipCodes saveOrUpdateSickTimeZipCodes(SickTimeZipCodes sickTimeZipCodes) throws Exception;

	public List<String> validateSickTimeZipCodeFromTo(SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception;


	public List<String> validateSickTimeZipCodeFromToWithId(SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception;

	public Integer validateZipCodeUsingOrNot(SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception;	
}

