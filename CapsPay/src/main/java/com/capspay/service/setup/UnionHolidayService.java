package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.setup.UnionHolidayDto;

public interface UnionHolidayService {
	
	List<UnionHolidayDto> getUnionHolidayList(Long contractId, Long unionLocalId) throws Exception;
	
	UnionHolidayDto saveOrUpdateUnionHoliday(UnionHolidayDto unionHolidayDto) throws Exception;
	
}
