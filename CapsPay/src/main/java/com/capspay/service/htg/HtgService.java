package com.capspay.service.htg;

import java.util.List;

import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;


public interface HtgService {

	List<TimecardGrossDto> applyHtgRules(TimecardDayDto timecardDayDto, HtgOtRule otRule);

}
