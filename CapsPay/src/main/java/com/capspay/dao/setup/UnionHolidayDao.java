package com.capspay.dao.setup;

import java.util.List;

import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.model.setup.UnionHoliday;

public interface UnionHolidayDao {

	List<UnionHolidayDto> getUnionHolidayList(Integer contractId, Integer unionLocalId);

	UnionHoliday saveOrUpdateUnionHoliday(UnionHoliday unionHoliday);

	UnionHolidayDto getUnionHolidayListById(Integer unionHolidayId);

	UnionHolidayDto addHolidayGroup(Integer contractId, Integer unionLocalId, Integer holidayGroup);
	
	List<UnionHolidayDto> getUnionHolidayCombo(Integer contractId, Integer unionLocalId);
}
