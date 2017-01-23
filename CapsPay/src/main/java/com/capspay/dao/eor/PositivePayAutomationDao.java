package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.PositivePayAutomationFileDto;

public interface PositivePayAutomationDao {
	
	public List<PositivePayAutomationFileDto> getPositivePayAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filterParams, Integer eorId);

}
