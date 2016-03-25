package com.capspay.service.htg;

import java.lang.reflect.InvocationTargetException;
import java.util.List;

import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;


public interface HtgService {
	List<TimecardGrossDto> applyHtgRules(CrewTimecardDayDto timecardDay, CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgOtRule otRule, HtgMpRule mpRule, HtgNpRule npRule, HtgCodRule codRule) throws IllegalAccessException, InvocationTargetException;
}
