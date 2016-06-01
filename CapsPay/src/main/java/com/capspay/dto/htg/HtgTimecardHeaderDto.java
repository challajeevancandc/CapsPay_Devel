package com.capspay.dto.htg;

import java.util.ArrayList;
import java.util.List;

public class HtgTimecardHeaderDto {
	
	List<HtgTimecardDayDto> timecardDayList = new ArrayList<HtgTimecardDayDto>();

	public List<HtgTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<HtgTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}
}
