package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.UnionHoliday;

public interface UnionHolidayDao {

	List<UnionHoliday> getUnionHolidayList();

	UnionHoliday saveOrUpdateUnionHoliday(UnionHoliday unionHoliday);
}
