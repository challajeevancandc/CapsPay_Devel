package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.UnionHolidayDto;

public interface UnionHolidayService {
	
	List<UnionHolidayDto> getUnionHolidayList(Integer contractId, Integer unionLocalId) throws Exception;
	
	UnionHolidayDto saveOrUpdateUnionHoliday(UnionHolidayDto unionHolidayDto) throws Exception;
	
	void addHolidayGroup(Integer contractId, Integer unionLocalId, Integer holidayGroup) throws Exception;
	
	List<UnionHolidayDto> getUnionHolidayCombo(Integer contractId, Integer unionLocalId) throws Exception;
}
