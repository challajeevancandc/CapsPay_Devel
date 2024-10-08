package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.STR_PERIOD;
import static com.capspay.utils.ApplicationConstants.STR_ZERO;
import static com.capspay.utils.ApplicationConstants.UNDER_SCORE;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.dao.common.CommonDao;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.dto.eor.PaymentRecordUpdateDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.EmailService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;
import com.capspay.utils.SftpService;

@Transactional
@Service(value = "directDepositAutomationService")
public class DirectDepositAutomationServiceImpl implements DirectDepositAutomationService {

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy_MM_dd_HH_mm_ss");
	SimpleDateFormat yymmddhhmm = new SimpleDateFormat("yyMMddHHmm");
	SimpleDateFormat yymmdd = new SimpleDateFormat("yyMMdd");
	SimpleDateFormat yyyymmdd = new SimpleDateFormat("yyyy-MM-dd");

	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	SftpService sftpService;
	
	@Autowired
	EmailService emailService;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getDirectDepositAutomationList bankId : "+ bankId);
		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString(), eorId);
			return directDepositAutomationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private StringBuilder getFilterParams(String filterParam) {

		StringBuilder filterParams = new StringBuilder();

		if (filterParam != null && !filterParam.isEmpty()) {

			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);

			for (Filter filter : filterList) {
				if ("checkNumber".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND checkNumber LIKE '%").append(filter.getValue()).append("%'");
				} else if ("employeeName".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND employeeName LIKE '%").append(filter.getValue()).append("%'");
				} else if ("ssn".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%").append(filter.getValue()).append( "%'");
				} else if ("amCustomerNumber".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND amCustomerNumber LIKE '%").append(filter.getValue()).append("%'");
				} else if ("invoiceGroupId".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%").append(filter.getValue()).append("%'");
				} else if ("invoiceIds".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND invoiceIds LIKE '%").append(filter.getValue()).append("%'");
				} else if ("batchIds".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND batchIds LIKE '%").append(filter.getValue()).append("%'");
				} else if ("checkDate".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND checkDate LIKE '%").append(filter.getValue()).append("%'");
				} else if ("checkAmount".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND checkAmount LIKE '%").append(filter.getValue()).append("%'");
				} else if ("ddEffectiveDate".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND ddEffectiveDate LIKE '%").append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}

	@Override
	public DirectDepositAutomationDto generateDDFile(List<DirectDepositAutomationDto> directDepositData) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> generateDDFile");
		
		DirectDepositAutomationDto directDepositAutomation = new DirectDepositAutomationDto();
		List<PaymentRecordUpdateDto> paymentList = new ArrayList<PaymentRecordUpdateDto>();
		PaymentRecordUpdateDto paymentRecordUpdateDto = new PaymentRecordUpdateDto();
		
		if (directDepositData != null) {
			String checkNumbers = "";
			String psPaymentIds = "";
			for (DirectDepositAutomationDto directDepositAutomationDto : directDepositData) {
				if (checkNumbers.length() > 0) {
					checkNumbers += ",";
					psPaymentIds += ",";
				}
				checkNumbers += directDepositAutomationDto.getCheckNumber().toString();
				psPaymentIds += directDepositAutomationDto.getPsPaymentId().toString();
			}
			int isDDGenerated = directDepositAutomationDao.checkDDGeneratedOrNot(checkNumbers, psPaymentIds);
			commonDao.saveScheduleJobLog(checkNumbers, "Direct Deposit", "isDDGenerated : " + isDDGenerated);
			if (isDDGenerated == 1) {
				directDepositAutomation.setErrorMessage("Warning - DD is already being generated for some Check Numbers for DD Effective Date " + directDepositData.get(0).getDdEffectiveDate() + ".");
				logger.info("Warning - DD is already being generated for some Check Numbers for DD Effective Date " + directDepositData.get(0).getDdEffectiveDate());
				return directDepositAutomation;
			} else {
				String uniqueFileName = (directDepositData.get(0).getEorId() == 1 ? "CAPS_DD_" : "PAI_DD_") + directDepositData.get(0).getEmployerBankAccountNumber() + UNDER_SCORE + directDepositData.get(0).getBankName().replace(EMPTY_SPACE, UNDER_SCORE) + UNDER_SCORE + sdf.format(new Date()) + ".txt";
				String directoryName = environment.getProperty("DD_FILESERVER_OUTPATH");
				DirectDepositAutomationDto ddInfo = directDepositData.get(0);
				BufferedWriter bfw = null;
				Long sumOfRoutingNumbers = 0L; 
				BigDecimal totalChecksAmount = BigDecimal.ZERO;
				String directDepositRecordHeaderLine1 = EMPTY_STRING;
				String directDepositRecordHeaderLine2 = EMPTY_STRING;
				String directDepositRecordFooterLine1 = EMPTY_STRING;
				String directDepositRecordFooterLine2 = EMPTY_STRING;
				String directDepositRecordFooterLine3 = EMPTY_STRING;
				
				boolean isSuccess = false; 
				File sourceFileName = null;
				
				try {
					sourceFileName = new File(directoryName, uniqueFileName);
					bfw = new BufferedWriter(new FileWriter(sourceFileName.getCanonicalPath()));
					Integer sequenceNumber = 1;
					
					BigDecimal sumOfCredits = BigDecimal.ZERO;
					BigDecimal sumOfDebits = BigDecimal.ZERO;
					commonDao.saveScheduleJobLog(checkNumbers, "Direct Deposit", "File writing initiated for file " + sourceFileName);
					// Header lines
					directDepositRecordHeaderLine1 = ddInfo.getAchFileHeaderRecordType() 
							+ ddInfo.getAchFileHeaderPriorityCode()  
							+ StringUtils.leftPad(ddInfo.getAchFileHeaderImmediateDestination(), 10, EMPTY_STRING)
							+ StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateOrigin(), 10, EMPTY_STRING) 
							+ yymmddhhmm.format(new Date()) 
							+ "A094101" 
							+ StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateDestinationName().toUpperCase(), 23, EMPTY_STRING)
							+ StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateOriginName(), 23, EMPTY_STRING);
	
					directDepositRecordHeaderLine2 = ddInfo.getAchBatchHeaderRecordType()
							+ ddInfo.getAchBatchHeaderServiceClassCode()
							+ "    "
							+ StringUtils.leftPad(ddInfo.getAchBatchHeaderCompanyName(), 16, EMPTY_STRING)
							+ StringUtils.leftPad(ddInfo.getAchBatchHeaderDiscretionaryData(), 16, EMPTY_STRING)
							+ ddInfo.getAchBatchHeaderCompanyId() 
							+ ddInfo.getAchBatchHeaderStandardEntryClassCode()
							+ ddInfo.getAchBatchHeaderCompanyEntryDescription() 
							+ yymmdd.format(yyyymmdd.parse(ddInfo.getDdEffectiveDate()))
							+ yymmdd.format(yyyymmdd.parse(ddInfo.getDdEffectiveDate())) 
							+ "   1"
							+ ddInfo.getAchBatchHeaderImmediateOriginDfi() + "0000001";
					
					
					bfw.write(StringUtils.rightPad(directDepositRecordHeaderLine1, 94, EMPTY_STRING));
					bfw.write("\r\n");
					bfw.write(StringUtils.rightPad(directDepositRecordHeaderLine2, 94, EMPTY_STRING));
					bfw.write("\r\n");
					
					// DD lines 
					for (DirectDepositAutomationDto directDepositAutomationDto : directDepositData) {
						paymentRecordUpdateDto = new PaymentRecordUpdateDto();
						String directDepositRecord = directDepositAutomationDto.getAchEntryDetailRecordType() 
								+ directDepositAutomationDto.getEmployeeTransactionCode() 
								+ directDepositAutomationDto.getEmployeeBankRouteNumber()
								+ StringUtils.rightPad(directDepositAutomationDto.getEmployeeBankAccountNumber(), 17, EMPTY_STRING)
								+ StringUtils.leftPad(directDepositAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP).toString().replace(STR_PERIOD, EMPTY_STRING),10, STR_ZERO)
								+ StringUtils.rightPad(directDepositAutomationDto.getSsn(), 15, EMPTY_STRING)
								+ (StringUtils.rightPad(directDepositAutomationDto.getEmployeeName(), 22, EMPTY_STRING)).substring(0, 22) + "  0"
								+ directDepositAutomationDto.getAchBatchHeaderImmediateOriginDfi()
								+ StringUtils.leftPad(sequenceNumber.toString(), 7, STR_ZERO);
						
						totalChecksAmount = totalChecksAmount.add(directDepositAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP));
						paymentRecordUpdateDto.setCheckNumber(directDepositAutomationDto.getCheckNumber());
						paymentRecordUpdateDto.setBatchNumber(ddInfo.getBatchNumber());
						paymentRecordUpdateDto.setPsPaymentId(directDepositAutomationDto.getPsPaymentId());
						
						if (directDepositAutomationDto.getAchEntryDetailRecordType().equals("6")) {
							if(directDepositAutomationDto.getEmployeeBankRouteNumber() != null && !directDepositAutomationDto.getEmployeeBankRouteNumber().isEmpty()) {
								sumOfRoutingNumbers = Long.parseLong(directDepositAutomationDto.getEmployeeBankRouteNumber()) + sumOfRoutingNumbers;
							} 
							
						}
						if (directDepositAutomationDto.getEmployeeTransactionCode().equals("22") || directDepositAutomationDto.getEmployeeTransactionCode().equals("32")) {
							sumOfCredits = sumOfCredits.add(directDepositAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP));
						}
						if (directDepositAutomationDto.getEmployerTransactionCode().equals("27") || directDepositAutomationDto.getEmployerTransactionCode().equals("37")) {
							sumOfDebits = sumOfDebits.add(directDepositAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP));
						}
						sequenceNumber++;
						bfw.write(StringUtils.rightPad(directDepositRecord, 94, EMPTY_STRING));
						bfw.write("\r\n");
						paymentList.add(paymentRecordUpdateDto);
					}
					
					// Footer lines
					directDepositRecordFooterLine1 = ddInfo.getAchEntryDetailRecordType() 
							+ ddInfo.getEmployerTransactionCode()
							+ ddInfo.getEmployerBankRouteNumber() 
							+ StringUtils.rightPad(ddInfo.getEmployerBankAccountNumber(), 17, EMPTY_STRING) 
							+ StringUtils.leftPad(totalChecksAmount.toString().replace(STR_PERIOD, EMPTY_STRING), 10, STR_ZERO)
							+ StringUtils.rightPad(ddInfo.getAchBatchHeaderCompanyId(), 15, EMPTY_STRING)
							+ StringUtils.rightPad(ddInfo.getCorpName(), 22, EMPTY_STRING).substring(0, 22) + EMPTY_SPACE + EMPTY_SPACE + STR_ZERO
							+ ddInfo.getAchBatchHeaderImmediateOriginDfi() 
							+ StringUtils.leftPad(sequenceNumber.toString(), 7, STR_ZERO);
	
					directDepositRecordFooterLine2 = ddInfo.getAchBatchControlRecordType()
							+ ddInfo.getAchBatchControlServiceClassCode()
							+ StringUtils.leftPad(directDepositData.size() + EMPTY_STRING, 6, STR_ZERO)
							+ StringUtils.leftPad(StringUtils.right(sumOfRoutingNumbers.toString(), 10), 10, STR_ZERO)
							+ StringUtils.leftPad(sumOfDebits.toString().replace(STR_PERIOD, EMPTY_STRING), 12, STR_ZERO) // sum_of_27_37_debits(12)
							+ StringUtils.leftPad(sumOfCredits.toString().replace(STR_PERIOD, EMPTY_STRING), 12, STR_ZERO) // sum_of_22_32_creidts(12)
							+ StringUtils.rightPad(ddInfo.getAchBatchHeaderCompanyId(), 16, EMPTY_STRING)
							+ StringUtils.rightPad(EMPTY_SPACE, 19, EMPTY_STRING)
							+ ddInfo.getAchBatchHeaderImmediateOriginDfi() + "0000001";
					
					directDepositRecordFooterLine3 = ddInfo.getAchFileControlRecordType()
							+ "000001"
							+ StringUtils.leftPad(((int)((float)(directDepositData.size()/10))) + EMPTY_STRING , 6, STR_ZERO)
							+ StringUtils.leftPad(directDepositData.size() + EMPTY_STRING, 8, STR_ZERO)
							+ StringUtils.leftPad(StringUtils.right(sumOfRoutingNumbers.toString(), 10), 10, STR_ZERO)
							+ StringUtils.leftPad(sumOfDebits.toString().replace(STR_PERIOD, EMPTY_STRING), 12, STR_ZERO) // sum_of_27_37_debits(12)
							+ StringUtils.leftPad(sumOfCredits.toString().replace(STR_PERIOD, EMPTY_STRING), 12, STR_ZERO) // sum_of_22_32_creidts(12)
							;
					
					bfw.write(StringUtils.rightPad(directDepositRecordFooterLine1, 94, EMPTY_STRING));
					bfw.write("\r\n");
					bfw.write(StringUtils.rightPad(directDepositRecordFooterLine2, 94, EMPTY_STRING));
					bfw.write("\r\n");
					bfw.write(StringUtils.rightPad(directDepositRecordFooterLine3, 94, EMPTY_STRING));
					isSuccess = true;

				} catch (IOException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				} finally {
					IOUtils.closeQuietly(bfw);
				}
				
	/*			if (isSuccess) {
					// Send file to VL traders using SFTP
					try {
						sftpService.sendFile(environment.getProperty("DD_USER_NAME"),
								environment.getProperty("DD_USER_PASSWD"),
								environment.getProperty("VLTRADER_SFTP_URL"),
								Integer.parseInt(environment.getProperty("VLTRADER_SFTP_PORT")), 
								environment.getProperty("DD_DIRECTORY"), sourceFileName);
					} catch (Exception e) {
						isSuccess = false;
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
				}*/
				
				// TODO : Email communication to group
			
				if (isSuccess) {
					commonDao.saveScheduleJobLog(checkNumbers, "Direct Deposit", "File writing finished for file " + sourceFileName + "with size "+sourceFileName.length() );
					directDepositAutomation.setSize(sourceFileName.length());
					directDepositAutomation.setGeneratedFileName(uniqueFileName);
					directDepositAutomation.setTotalChecksAmount(totalChecksAmount);
					directDepositAutomation.setGeneratedFileName(uniqueFileName);
					directDepositAutomation.setCheckCount(directDepositData.size());
					directDepositAutomation.setCheckNumbers(paymentList);
				} else {
					commonDao.saveScheduleJobLog(checkNumbers, "Direct Deposit", "File writing failed " + sourceFileName  );
					directDepositAutomation = null;
				}	
			}
		}
		
		return directDepositAutomation;
	}

	@Override
	public int updateChecksAsSentToBank(List<PaymentRecordUpdateDto> checkNumbers) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> updateChecksAsSentToBank ");
		return directDepositAutomationDao.updateChecksAsSentToBank(checkNumbers);
	}

	@Override
	public int getLatestBatchNumber() throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getLatestBatchNumber");
		return directDepositAutomationDao.getLatestBatchNumber();
	}

	@Override
	public void updateBatchNumberForBank(int batchNumber, int bankId) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> updateBatchNumberForBank");
		directDepositAutomationDao.updateBatchNumberForBank(batchNumber, bankId);
	}
}
