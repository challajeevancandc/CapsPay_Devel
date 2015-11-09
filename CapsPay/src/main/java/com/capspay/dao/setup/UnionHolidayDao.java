package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.model.setup.UnionHoliday;

public interface UnionHolidayDao {

	List<UnionHolidayDto> getUnionHolidayList(Long contractId, Long unionLocalId);

	UnionHoliday saveOrUpdateUnionHoliday(UnionHoliday unionHoliday);
	
	UnionHolidayDto getUnionHolidayListById(Long unionHolidayId);
	
	UnionHolidayDto addHolidayGroup(Long contractId, Long unionLocalId, Integer holidayGroup);
}
