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
//			BigDecimal fedralTaxTotal;
//			BigDecimal earningWages;
			List<PayrollHistoryDeductionsDto> payrollHistoryDeductionsList = new ArrayList<PayrollHistoryDeductionsDto>();
			PayrollHistoryDeductionsDto payrollHistoryDeductionsDto = new PayrollHistoryDeductionsDto();
			PayrollHistoryEarningsDto payrollHistoryEarnings = new PayrollHistoryEarningsDto();
			List<PayrollHistoryEftInformationDto> payrollHistoryEftInformation = new ArrayList<PayrollHistoryEftInformationDto>();
			PayrollHistoryFedaralDto payrollHistoryFedaral = new PayrollHistoryFedaralDto();
			List<PayrollHistoryLocalDto> payrollHistoryLocal = new ArrayList<PayrollHistoryLocalDto>();
			List<PayrollHistoryStateDto> payrollHistoryState = new ArrayList<PayrollHistoryStateDto>();
			List<PayrollHistoryW4InformationDto> payrollHistoryW4InformationList = new ArrayList<PayrollHistoryW4InformationDto>();
			PayrollHistoryEmployerContributionDto payrollHistoryEmployerContribution = new PayrollHistoryEmployerContributionDto();
			PayrollHistoryDetailDto payrollHistoryDetail = new PayrollHistoryDetailDto();
			PayrollHistoryLocalDto payrollHistoryLocalDto = new PayrollHistoryLocalDto();
			PayrollHistoryStateDto payrollHistoryStateDto = new PayrollHistoryStateDto();

			payrollHistoryEarnings = this.payrollHistoryDao.getPayrollHistoryEarningsDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			if (payrollHistoryEarnings != null) {
				paySheetId = payrollHistoryEarnings.getPaySheetId();
			}
			payrollHistoryDeductionsList = this.payrollHistoryDao.getPayrollHistoryDeductionsList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom,checkDateTo, taxYear, quarter);
			payrollHistoryEftInformation = this.payrollHistoryDao.getPayrollHistoryEtfInformationDetails(eorEmployeeId);
			payrollHistoryFedaral = this.payrollHistoryDao.getPayrollHistoryFedaralDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryEmployerContribution = this.payrollHistoryDao.getPayrollHistoryFedaralemployeeContributionDetails(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryLocal = this.payrollHistoryDao.getPayrollHistoryLocalDetailList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
			payrollHistoryState = this.payrollHistoryDao.getPayrollHistoryStateDetailList(eorEmployeeId, paySheetId, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);

			payrollHistoryW4InformationList = this.payrollHistoryDao.getPayrollHistoryW4InformationDetail(eorEmployeeId, checkNumber);

			if (payrollHistoryDeductionsList.size() > 0) {
				payrollHistoryDeductionsDto = payrollHistoryDeductionsList.get(0);
				payrollHistoryDetail.setDeductionsTotal(payrollHistoryDeductionsDto.getAmount());
				payrollHistoryDeductionsList.remove(0);
			}

			if (payrollHistoryLocal.size() > 0) {
				payrollHistoryLocalDto = payrollHistoryLocal.get(0);
				payrollHistoryDetail.setLocalTaxTotal(payrollHistoryLocalDto.getLocalWh());
				payrollHistoryLocal.remove(0);
			}

			if (payrollHistoryState.size() > 0) {
				payrollHistoryStateDto = payrollHistoryState.get(0);
				payrollHistoryDetail.setStateTaxTotal(payrollHistoryStateDto.getStateTaxTotal());
				payrollHistoryState.remove(0);
			}
			
			/*if (payrollHistoryEarnings != null) {
				payrollHistoryDetail.setWagesTotal(payrollHistoryEarnings.getTotalWages());
				payrollHistoryDetail.setHoursTotal(payrollHistoryEarnings.getHoursTotal());
				earningWages = payrollHistoryEarnings.getRegularWages().add(payrollHistoryEarnings.getOvertimeWages()).add(payrollHistoryEarnings.getHolidayWages().add(payrollHistoryEarnings.getVacationWages()).add(payrollHistoryEarnings.getPersonalWages().add(payrollHistoryEarnings.getSickWages())));
				payrollHistoryDetail.setEarningWages(earningWages);
			}*/
			payrollHistoryDetail.setPayrollHistoryDeductions(payrollHistoryDeductionsList);

			/*if (payrollHistoryFedaral != null) {
				fedralTaxTotal = payrollHistoryFedaral.getFederalWHAmount().add(payrollHistoryFedaral.getFicaWHAmount()).add(payrollHistoryFedaral.getMediWHAmount());
				payrollHistoryDetail.setFederalTaxTotal(fedralTaxTotal);
			}*/
			payrollHistoryDetail.setPayrollHistoryEarnings(payrollHistoryEarnings);
			payrollHistoryDetail.setPayrollHistoryEftInformation(payrollHistoryEftInformation);
			payrollHistoryDetail.setPayrollHistoryFedaral(payrollHistoryFedaral);
			payrollHistoryDetail.setPayrollHistoryLocal(payrollHistoryLocal);
			payrollHistoryDetail.setPayrollHistoryState(payrollHistoryState);
			payrollHistoryDetail.setPayrollHistoryW4Information(payrollHistoryW4InformationList);
			payrollHistoryDetail.setPayrollHistoryEmployerContribution(payrollHistoryEmployerContribution);

			return payrollHistoryDetail;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
