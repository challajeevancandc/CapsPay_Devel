package com.capspay.service.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.MonthlyWageCountDto;

public interface MonthlyWageCountService {
	
	public List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) throws Exception;

}
