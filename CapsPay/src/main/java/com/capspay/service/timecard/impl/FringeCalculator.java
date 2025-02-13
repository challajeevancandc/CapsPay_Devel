package com.capspay.service.timecard.impl;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.Map;

import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.model.eor.TimecardMessage;
import com.capspay.dao.common.CommonDao;
import org.springframework.beans.factory.annotation.Autowired;

public class FringeCalculator {

	// @Autowired
	TimecardMessageDao timecardMessageDao;

	// @Autowired
	FringeDao fringeDao;

	@Autowired
	CommonDao commonDao;

	// @Autowired
	private static final Logger logger = LoggerFactory.getLogger(FringeCalculator.class);

	private static final SimpleDateFormat DATE_FORMAT_WITH_TIME = new SimpleDateFormat("MM/dd/yyyy hh:mm:ss.SSS");
	private static final SimpleDateFormat DATE_FORMAT_LOGGER = new SimpleDateFormat("hh:mm:ss MM/dd/yyyy");
	private static final SimpleDateFormat DATE_FORMATE_DAY_OF_WEEK = new SimpleDateFormat("E");
	private static final SimpleDateFormat DATE_FORMAT_SHORT = new SimpleDateFormat("MM/dd");
	private static final Calendar calendar = Calendar.getInstance();

	private TimecardMessage timecardMessage = new TimecardMessage();

	private BigDecimal employeeTotal = BigDecimal.ZERO;
	private BigDecimal employerTotal = BigDecimal.ZERO;
	private BigDecimal totalFringeHours = BigDecimal.ZERO;
	private String calculationError = "";
	private boolean isFringeWritten = false;
	private int batchId = 0;
	private int timecardHeaderUpdateCount = 0;
	private String previousTimecardDayId = "";

	public boolean calculateTimeCardFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) {
		boolean result = true;
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		BigDecimal currentEmployeeTotal = BigDecimal.ZERO;
		try {
			/*			
			timecardMessage.setProcessType("Fringe");
			timecardMessage.setUpdateUser(new Long(userId));
			timecardMessage.setBatchId(0);
			timecardMessage.setTimecardHeaderId((int) timecardHeaderId);
			timecardMessageDao.deleteTimecardMessage(timecardMessage);*/
			
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("timecardHeaderId", timecardHeaderId);
			params.put("batchId", 0);
			params.put("processType", "Fringe");
			params.put("updateUser", userId);
			
			timecardMessageDao.deleteTimecardMessage(params);	
			

			if (calculateEmployeeFringes) {
				currentEmployeeTotal = fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
				deleteTimecardGrossByPrimaryHeaderKey(timecardHeaderId, userId);
				deleteFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}
			// Delete only employer fringe records
			else {
				deleteEmployerFringeByPrimaryHeaderKey(timecardHeaderId, userId);
			}

			boolean calculateFringes = getContractCalculateFringes(timecardHeaderId);
			FringeRuleDto previousFringeRule = null;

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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,methodName,"Exception during Fringe processing: "+ ExceptionUtils.getStackTrace(e), "");
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Exception during Fringe processing");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Employer Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC Fringes for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			timecardMessage.setSeverity("E");
			timecardMessage.setComputeMessage("Error deleting Fringe TC_TIMECARD_GROSS for TCH " + timecardHeaderId + " for IdUser " + userId + ", contact System Support");
			if (timecardMessage.getBatchId() == null || timecardMessage.getBatchId() == 0) {
				timecardMessage.setBatchId(null);
			}
			if (timecardMessage.getTimecardHeaderId() == null || timecardMessage.getTimecardHeaderId() == 0) {
				timecardMessage.setTimecardHeaderId(null);
			}
			timecardMessageDao.insertTimecardMessageData(timecardMessage);
			//timecardMessage.setComputeMessage(e.toString());
			//timecardMessageDao.insertTimecardMessageData(timecardMessage);
		}
		return result;
	}

	private BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId) {
		BigDecimal result = fringeDao.fetchCurrentPaycardGrossFringeForTimecardHeader(timecardHeaderId);
		return result;
	}

	public void setTimecardMessageDao(TimecardMessageDao timecardMessageDao) {
		this.timecardMessageDao = timecardMessageDao;
	}

	public void setFringeDao(FringeDao fringeDao) {
		this.fringeDao = fringeDao;
	}

}
