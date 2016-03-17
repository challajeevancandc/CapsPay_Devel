package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.timecard.FringeDto;

public interface FringeDao {
	
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes);

	public BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId);

	public boolean deleteTimecardGrossFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception;

	public boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception;

	public boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId) throws Exception;

	public boolean getContractCalculateFringes(long timecardHeaderId);

}
