package com.capspay.service.inquiry.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.PayrollHistoryDao;
import com.capspay.dto.inquiry.PayrollHistoryDeductionsDto;
import com.capspay.dto.inquiry.PayrollHistoryDetailDto;
import com.capspay.dto.inquiry.PayrollHistoryEarningsDto;
import com.capspay.dto.inquiry.PayrollHistoryEftInformationDto;
import com.capspay.dto.inquiry.PayrollHistoryEmployerContributionDto;
import com.capspay.dto.inquiry.PayrollHistoryFedaralDto;
import com.capspay.dto.inquiry.PayrollHistoryLocalDto;
import com.capspay.dto.inquiry.PayrollHistoryStateDto;
import com.capspay.dto.inquiry.PayrollHistoryW4InformationDto;
import com.capspay.service.inquiry.PayrollHistoryService;

@Transactional
@Service(value = "payrollHistoryService")
public class PayrollHistoryServiceImpl implements PayrollHistoryService {
	
	private static final Logger logger = LoggerFactory.getLogger(PayrollHistoryServiceImpl.class);
	
	@Autowired
	private PayrollHistoryDao payrollHistoryDao;

	@Override
	public PayrollHistoryDetailDto getPayrollHistoryDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception {
		logger.info("PayrollHistoryServiceImpl -> getPayrollHistoryDetails");
		
		try {
			List<PayrollHistoryDeductionsDto> payrollHistoryDeductionsList = new ArrayList<PayrollHistoryDeductionsDto>();
			PayrollHistoryEarningsDto payrollHistoryEarnings = new PayrollHistoryEarningsDto();
			PayrollHistoryEftInformationDto payrollHistoryEftInformation = new PayrollHistoryEftInformationDto();
			PayrollHistoryFedaralDto payrollHistoryFedaral = new PayrollHistoryFedaralDto();
			List<PayrollHistoryLocalDto> payrollHistoryLocal = new ArrayList<PayrollHistoryLocalDto>();
			List<PayrollHistoryStateDto> payrollHistoryState = new ArrayList<PayrollHistoryStateDto>();
			PayrollHistoryW4InformationDto payrollHistoryW4Information = new PayrollHistoryW4InformationDto();
			PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution = new PayrollHistoryEmployerContributionDto();
			PayrollHistoryDetailDto payrollHistoryDetail = new PayrollHistoryDetailDto();
			
			payrollHistoryEarnings = this.payrollHistoryDao.getPayrollHistoryEarningsDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			if (payrollHistoryEarnings != null) {
				paySheetId = payrollHistoryEarnings.getPaySheetId();
			}
			payrollHistoryDeductionsList = this.payrollHistoryDao.getPayrollHistoryDeductionsList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryEftInformation = this.payrollHistoryDao.getPayrollHistoryEtfInformationDetails(eorEmployeeId);
			payrollHistoryFedaral = this.payrollHistoryDao.getPayrollHistoryFedaralDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryEmployerContribution = this.payrollHistoryDao.getPayrollHistoryFedaralemployeeContributionDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryLocal = this.payrollHistoryDao.getPayrollHistoryLocalDetailList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryState = this.payrollHistoryDao.getPayrollHistoryStateDetailList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryW4Information = this.payrollHistoryDao.getPayrollHistoryW4InformationDetail(eorEmployeeId);
			
			payrollHistoryDetail.setPayrollHistoryDeductions(payrollHistoryDeductionsList);
			payrollHistoryDetail.setPayrollHistoryEarnings(payrollHistoryEarnings);
			payrollHistoryDetail.setPayrollHistoryEftInformation(payrollHistoryEftInformation);
			payrollHistoryDetail.setPayrollHistoryFedaral(payrollHistoryFedaral);
			payrollHistoryDetail.setPayrollHistoryLocal(payrollHistoryLocal);
			payrollHistoryDetail.setPayrollHistoryState(payrollHistoryState);
			payrollHistoryDetail.setPayrollHistoryW4Information(payrollHistoryW4Information);
			payrollHistoryDetail.setPayrollHistoryEmployerContribution(payrollHistoryEmployerContribution);
			
			return payrollHistoryDetail;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
