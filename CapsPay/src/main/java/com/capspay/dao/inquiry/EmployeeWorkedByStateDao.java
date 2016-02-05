package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;

public interface EmployeeWorkedByStateDao {

	public List<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String workState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidatedBy,
			Integer weekStartDay, Integer pageOffset, Integer pageLimit);
	
}
