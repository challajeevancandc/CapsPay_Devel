package com.capspay.service.batch.Impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.service.batch.TimecardService;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl implements TimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);
	
	@Autowired
	TimecardDao timecardDao;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsList");
		try {
			List<TimecardDto> tcList = new ArrayList<TimecardDto>();
			tcList = timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser);
			return tcList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer getTimecardsListTotal(Long batchId, String lastName) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsListTotal");
		try {
			return timecardDao.getTimecardsListTotal(batchId, lastName);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId,  Integer isClientUser) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardHeaderDetails");
		try {
			TimecardDto timecardDto = new TimecardDto(); 
			TimecardHeaderDetailsDto timecardHeaderDetailsDto = new TimecardHeaderDetailsDto();
			// To get Batch Status
			timecardHeaderDetailsDto = timecardDao.getTimecardStatus(batchId, isClientUser);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchId(batchId);
				timecardDto.setBatchStatus(timecardHeaderDetailsDto.getBatchStatus());
				timecardDto.setProcessStatus(timecardHeaderDetailsDto.getProcessStatus());
				timecardDto.setDueDate(timecardHeaderDetailsDto.getDueDate());
				timecardDto.setCreatedDate(timecardHeaderDetailsDto.getCreatedDate());
				timecardDto.setBatchType(timecardHeaderDetailsDto.getBatchType());
				timecardDto.setIsChecksPrinted(timecardHeaderDetailsDto.getIsChecksPrinted());
				if (timecardHeaderDetailsDto.getReportAuditId() != null){
					timecardDto.setReportAuditId(timecardHeaderDetailsDto.getReportAuditId());
				}
				timecardDto.setOfficeId(timecardHeaderDetailsDto.getOfficeId());
				timecardDto.setOfficeInvoiceId(timecardHeaderDetailsDto.getOfficeInvoiceId());
				timecardDto.setIsEtcBatch(timecardHeaderDetailsDto.getIsEtcBatch());
				timecardDto.setIsReviewed(timecardHeaderDetailsDto.getIsReviewed());
				timecardDto.setInvoiceGroupId(timecardHeaderDetailsDto.getInvoiceGroupId());
				
			}
			// To get Batch totals
			timecardHeaderDetailsDto = timecardDao.getBatchTotals(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setTimecardCount(timecardHeaderDetailsDto.getTimecardCount());
				timecardDto.setBatchTotalGross(timecardHeaderDetailsDto.getBatchTotalGross());
				timecardDto.setBatchTotalEstimatedGross(timecardHeaderDetailsDto.getBatchTotalEstimatedGross());
			}
			
			 // to get Count of Flags and Errors
			timecardHeaderDetailsDto = timecardDao.getTimecardFlagsAndErrorCount(batchId);
			if (timecardHeaderDetailsDto != null) {
				timecardDto.setBatchFlaggedCount(timecardHeaderDetailsDto.getBatchFlaggedCount());
				timecardDto.setBatchErrorCount(timecardHeaderDetailsDto.getBatchErrorCount());
			}
			return timecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action) throws Exception {
		logger.info("TimecardServiceImpl -> updateBatch");
		TimecardDto timecardDto = new TimecardDto();
		System.out.println(action);
		System.out.println(isErrored);
		System.out.println(isZeroGross);
		try {
			// Approve Batch
			if (action.equalsIgnoreCase("Approve")) {
				System.out.println("1");
				if (isErrored == 1) {
					System.out.println("2");
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with errors ");
					timecardDto.setUpdateCount(-1);
				} else if (isZeroGross == 1) {
					System.out.println("3");
					timecardDto.setErrorMessage("Cannot approve batch - there are cards with zero gross ");
					timecardDto.setUpdateCount(-1);
				} else {
					System.out.println("4");
					System.out.println("--Approve");
					this.timecardDao.approveBatch(batchId, updateUser);
				}
			}
			
			// Submit to CAPS (Received by CAPS)
			if (action.equalsIgnoreCase("SubmitToCaps")) {
				System.out.println("5");
				if (isErrored == 1) {
					timecardDto.setErrorMessage("Cannot submit batch - there are cards with errors ");
					timecardDto.setUpdateCount(-1);
				} else if (isZeroGross == 1) {
					System.out.println("6");
					timecardDto.setErrorMessage("Cannot submit batch - there are cards with zero gross ");
					timecardDto.setUpdateCount(-1);
				} else {
					System.out.println("7");
					System.out.println("SubmitToCaps");
					this.timecardDao.approveBatch(batchId, updateUser);
				}
			}
			
			//Reopen Approved Batch
			if (action.equalsIgnoreCase("ReOpen")) {
				System.out.println("8");
				System.out.println("ReOpen");
				this.timecardDao.reOpenBatch(batchId, updateUser);
			}
			
			return timecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
