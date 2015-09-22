package com.capspay.dao.rules;

import java.util.List;

import com.capspay.model.rules.ChangeOfDay;

public interface ChangeOfDayDao {

	List<ChangeOfDay> getChangeOfDayComboList();
	
	List<ChangeOfDay> getChangeOfDayList();
	
	ChangeOfDay saveOrUpdateChangeOfDay(ChangeOfDay changeOfDay);
}
