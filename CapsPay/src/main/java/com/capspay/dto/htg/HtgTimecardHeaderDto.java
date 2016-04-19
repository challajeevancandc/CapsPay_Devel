package com.capspay.dto.htg;

import java.util.List;

public class HtgTimecardHeaderDto {

	private List<HtgTimecardDayDto> timecardDayList;

	public List<HtgTimecardDayDto> getTimecardDayList() {
		return timecardDayList;
	}

	public void setTimecardDayList(List<HtgTimecardDayDto> timecardDayList) {
		this.timecardDayList = timecardDayList;
	}
}
