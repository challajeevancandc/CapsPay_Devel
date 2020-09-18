package com.capspay.service.htg;

import java.util.List;

import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgTimecardDayDto;
import com.capspay.dto.htg.HtgTimecardHeaderDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.model.timecard.HtgTimecardLog;


public interface HtgService {

/*	void applyHtgRules(CrewTimecardHeaderDto tch, CrewTimecardDayDto timecardDay, CrewTimeCardHtgDetails htgDetails,
			HtgOtRule otRule, HtgMpRule mpRule, HtgNpRule npRule, HtgCodRule codRule, int dayIndex)
			throws Exception;*/

	void applyHtgRules(HtgTimecardHeaderDto tch, HtgTimecardDayDto timecardDay, CrewTimeCardHtgDetails htgDetails,
			HtgOtRule otRule, HtgMpRule mpRule, HtgNpRule npRule, HtgCodRule codRule, int dayIndex) throws Exception;

	void insertHtgLogs(List<HtgTimecardLog> htgLogList, Long batchId, Long timecardHeaderId, Integer updateUser);
}
