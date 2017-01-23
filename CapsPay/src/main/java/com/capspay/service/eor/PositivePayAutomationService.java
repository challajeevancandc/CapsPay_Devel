package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.PositivePayAutomationFileDto;

public interface PositivePayAutomationService {
	
	public PositivePayAutomationFileDto generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayAutomationData) throws Exception;
	
	public List<PositivePayAutomationFileDto> getPositivePayAutomationDataList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception;

}
