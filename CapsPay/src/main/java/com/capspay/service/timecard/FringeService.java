package com.capspay.service.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.timecard.FringeDto;

public interface FringeService {
	
	public List<FringeDto> getTimecardFringeList( Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes ) throws Exception;
	
	public List<FringeDto> saveOrUpdateFringes(List<FringeDto> fringeList)  throws Exception;
	
	Integer calculateTimeCardFringes(long idTimecardHeader, int idUser, boolean calcEmployeeFringes, boolean calcAccruals);
	
	List<TimeCardMessageDto> getTimecardMessagesList(Integer timecardHeaderId);
	
	Integer checkTimecardIsErrored(Long timecardHeaderId);
	
	public boolean updateTimecardHeaderErrorFlag(long timecardHeaderId, boolean error);

	Integer calculateFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) throws Exception;

	void updateTCHTotalGrossAfterFringeCalculation(long timecardHeaderId, BigDecimal totalGross);
}
