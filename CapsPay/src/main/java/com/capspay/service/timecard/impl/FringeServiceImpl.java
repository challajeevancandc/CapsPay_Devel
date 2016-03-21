package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.service.timecard.FringeService;

@Service(value = "fringeService")
@Transactional
public class FringeServiceImpl implements FringeService {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeServiceImpl.class);

	@Autowired
	private FringeDao fringeDao;
	
	@Autowired
	TimecardMessageDao timecardMessageDao;
	
	// @Autowired

/*		private static final SimpleDateFormat DATE_FORMAT_WITH_TIME = new SimpleDateFormat("MM/dd/yyyy hh:mm:ss.SSS");
		private static final SimpleDateFormat DATE_FORMAT_LOGGER = new SimpleDateFormat("hh:mm:ss MM/dd/yyyy");
		private static final SimpleDateFormat DATE_FORMATE_DAY_OF_WEEK = new SimpleDateFormat("E");
		private static final SimpleDateFormat DATE_FORMAT_SHORT = new SimpleDateFormat("MM/dd");
		private static final Calendar calendar = Calendar.getInstance();*/

		private TimecardMessage timecardMessage = new TimecardMessage();

		private BigDecimal employeeTotal = new BigDecimal("0.00");
		private BigDecimal employerTotal = new BigDecimal("0.00");
/*		private BigDecimal totalFringeHours = new BigDecimal("0.00");
		private String calculationError = "";*/

		private boolean isFringeWritten = false;
		
		private int batchId = 0;
		/*	private int timecardHeaderUpdateCount = 0;*/
		private String previousTimecardDayId = "";


	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) throws Exception {
		logger.info("FringeServiceImpl -> getTimecardFringeList");
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		try {
			fringeDtoList = fringeDao.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);		
			return fringeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public boolean calculateTimeCardFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) {

		boolean result = true;
		@SuppressWarnings("unused")
		BigDecimal currentEmployeeFringeTotal = new BigDecimal("0.00");
		try {
		
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("timecardHeaderId", timecardHeaderId);
			params.put("batchId", 0);
			params.put("processType", "Fringe");
			params.put("updateUser", userId);
			
			// Delete timeCardMessages
			timecardMessageDao.deleteTimecardMessage(params);	
			
			//Delete both employer and employee fringe records
			if (calculateEmployeeFringes) {
				currentEmployeeFringeTotal = fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
				deleteTimecardGrossByPrimaryHeaderKey(timecardHeaderId, userId);
				deleteFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}
			// Delete only employer fringe records
			else {
				deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}

			boolean calculateFringes = getContractCalculateFringes(timecardHeaderId);
			FringeRuleDetailDto previousFringeRule = null;

			if (calculateFringes) {

				// 1st Pass - Holiday and Vacation (Pay to Employee) only
				// ======================================================
				previousFringeRule = null;

				if (calculateEmployeeFringes) {

					isFringeWritten = false;

					/*
					 * if (!processResultSet(1, timecardHeaderId, userId,
					 * previousFringeRule, employeeTotal, 0)) {
					 * 
					 * result = false;
					 * 
					 * }
					 * 
					 * if ((result) && (isFringeWritten)) {
					 * 
					 * FringeDto fringe = new FringeDto(); fringe.set(batchId);
					 * fringe.setIdTimecardHeader(idTimecardHeader);
					 * fringe.setUpdateUser(idUser);
					 * 
					 * TcTimecardHeaderRow timecard =
					 * TcTimeCardHeaderSqlServiceImpl
					 * .fetchTcTimecardHeaderRowById(idTimecardHeader);
					 * if(timecard.getTimecardType().equalsIgnoreCase("HRC")){
					 * //Write "Pay To Employee" Fringe Rows to Pay Card Gross
					 * using tc_employee_fringe_to_pc_pay_card_gross_insert
					 * sqlMapper
					 * .update("TcFringeSqlMap.insertPayCardGrossForEmployeeFringe"
					 * , sqlRow);
					 * TcTimeCardHeaderSqlServiceImpl.refreshTcTimecardHeader3
					 * (timecard); } else{ //Write "Pay To Employee" Fringe Rows
					 * to Pay Card Gross using sp_accept_batch
					 * sqlMapper.insert("TcFringeSqlMap.insertPayCardGross",
					 * sqlRow); }
					 * 
					 * }
					 * 
					 * }
					 * 
					 * //2nd Pass - All Fringes except Holiday and Vacation
					 * //==================================================
					 * 
					 * prevSqlRow = null; //Pass null as currFringe Total for
					 * Employer fringes if (!processResultSet(2,
					 * idTimecardHeader, idUser, prevSqlRow, null,
					 * calcAccruals?1:0)) {
					 * 
					 * rc = false;
					 * 
					 * }
					 * 
					 * }
					 * 
					 * if ((!rc) && (!calcError.equals("Y"))) {
					 * 
					 * updateTCHErrorFlag(idTimecardHeader, sqlMapper, true);
					 * 
					 * }
					 */
				}
			}
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;
		}

		return result;
	
	}
	
	private boolean getContractCalculateFringes(long timecardHeaderId) {
		boolean result;
		result = fringeDao.getContractCalculateFringes(timecardHeaderId);
		return result;
	}

	private boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Employer Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}

	private boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}

	private boolean deleteTimecardGrossByPrimaryHeaderKey(long timecardHeaderId, int userId) {
		boolean result = true;
		try {
			result = fringeDao.deleteTimecardGrossFringeByPrimaryHeaderKey(timecardHeaderId);
		} catch (Exception e) {
			result = false;
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC_TIMECARD_GROSS for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}
	
	private BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		BigDecimal result = fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
		return result;
	}

	public boolean processResultSet(int pass, long timecardHeaderId, int userId, FringeRuleDetailDto previousFringeRule, BigDecimal currentEmployeeFringeTotal, int calculateAccruals) {
		int numOfElements = 0;
		boolean result = true;
		int timecardHeaderUpdateCount = 0;

		List<FringeRuleDetailDto> fringeDetailList = null;
		FringeRuleDetailDto fringeDetails = null;
  		
		//rowList = null;
		fringeDetails = new FringeRuleDetailDto();
		
		
/*		//here - move any selection crit to sqlRow
		sqlRow.setPass(pass);
		sqlRow.setCalculateAccruals(calculateAccruals);
   		sqlRow.setTimecardHeaderId(timecardHeaderId);
   		sqlRow.setUpdateUser(userId);*/
   		
		fringeDetailList = fringeDao.getFringeRuleDetailList(timecardHeaderId, pass, calculateAccruals);
   		
		if (pass == 1) {
			logger.info("First Pass - Loading PCG / Fringe Rule Line rows from SQL for Holiday / Vacation only");
		}
		else {
			logger.info("Main Pass - Loading PCG / Fringe Rule Line rows from SQL");
		}
		
		if (fringeDetailList != null) {
			numOfElements = fringeDetailList.size();
		}

		else {
			numOfElements = 0;
		}
		
		if (numOfElements == 0) {
			numOfElements = 1;
		}
		
		Iterator listIterator = null;
			
		if (fringeDetailList != null) {

			listIterator = fringeDetailList.iterator();

			if (listIterator.hasNext()) {

				fringeDetails = (FringeRuleDetailDto) listIterator.next();
				batchId = fringeDetails.getBatchId();

			} else {

				fringeDetails = null;
				previousFringeRule = null;

			}

		} else {
			fringeDetails = null;
			previousFringeRule = null;

		}
		
		if (pass != 1) {

			int noPension = 1;
			
			if (fringeDetails != null) {

				noPension = 0;

			}

			//Update TCH No Pension Flag
			updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);
			
		}
		
		while (fringeDetails != null) {

			long previousTimecardHeaderId = fringeDetails.getTimecardHeaderId();
			
			if (Integer.parseInt(fringeDetails.getTimecardDayId()) > 0) {
				previousTimecardDayId = fringeDetails.getTimecardDayId();
			}
			timecardHeaderUpdateCount = fringeDetails.getTimeCardHeaderUpdateCount();
			employeeTotal = new BigDecimal("0.00");
			employerTotal = new BigDecimal("0.00");
			
		}
		return true;

	}
	
	/**
	 * Clear Fringes 
	 *
	 */
	public void clearFringes(FringeRuleDetailDto sqlRow) {  
		
		//Reset Episode Accumulators
		/*for (int i = 0; i < sqlRow.getm; i++) {
			
			for (int j = 0; j < sqlRow.getMaxSumFringes(); j++) {
				
				sqlRow.setFringeEpisodeLine(-1, i, j);
				sqlRow.setFringeEpisodeAmount(new BigDecimal("0"), i, j);
				
			}

			sqlRow.setCurrentEpisodeFringe(-1, i);
			
		}
		
		//Reset Project Accumulators
		for (int i = 0; i < sqlRow.getMaxSumFringes(); i++) {
			
			sqlRow.setFringeProjectLine(-1, i);
			sqlRow.setFringeProjectAmount(new BigDecimal("0"), i);
			
		}

		sqlRow.setCurrentProjectFringe(-1);
		
		//Reset Annual Accumulators
		for (int i = 0; i < sqlRow.getMaxSumFringes(); i++) {
			
			sqlRow.setFringeAnnualLine(-1, i);
			sqlRow.setFringeAnnualAmount(new BigDecimal("0"), i);
			
		}

		sqlRow.setCurrentAnnualFringe(-1);

		sqlRow.setTotalEmployerFringes(new BigDecimal("0"));
		sqlRow.setTotalEmployeeFringes(new BigDecimal("0"));
		sqlRow.setTotalAccrueFringes(new BigDecimal("0"));*/
		
	}
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, int noPension) {

		boolean result = true;

		try {
			logger.info("Updating TCH No Pension Flag " + timecardHeaderId);

			result = fringeDao.updateTimecardHeaderNoPensionFlag(timecardHeaderId, noPension);

		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			timecardMessage.setComputeMessage(e.toString());
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			result = false;

		}

		return result;

	}
 
	
	public void setTimecardMessageDao(TimecardMessageDao timecardMessageDao) {
		this.timecardMessageDao = timecardMessageDao;
	}

	public void setFringeDao(FringeDao fringeDao) {
		this.fringeDao = fringeDao;
	}

	

}
