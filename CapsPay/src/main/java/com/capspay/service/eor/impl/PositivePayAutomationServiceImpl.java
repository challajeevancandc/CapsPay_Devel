package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.HYPHEN;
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

import com.capspay.dao.eor.PositivePayAutomationDao;
import com.capspay.dto.eor.PaymentRecordUpdateDto;
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.EmailService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;
import com.capspay.utils.SftpService;

@Transactional
@Service(value = "positivePayAutomationService")
public class PositivePayAutomationServiceImpl implements PositivePayAutomationService {
	
private static final Logger logger = LoggerFactory.getLogger(PositivePayAutomationServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd_HH_mm_ss");
	SimpleDateFormat checkDateFormat = new SimpleDateFormat("MM/dd/yyyy");
	SimpleDateFormat yyyymmdd = new SimpleDateFormat("yyyyMMdd");
	SimpleDateFormat mmddyyyy = new SimpleDateFormat("MMddyyyy");

	@Autowired
	PositivePayAutomationDao positivePayAutomationDao;
	
	@Autowired
	Environment environment;
	
	@Autowired
	SftpService sftpService;
	
	@Autowired
	EmailService emailService;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<PositivePayAutomationFileDto> getPositivePayAutomationDataList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception {

		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<PositivePayAutomationFileDto> positivePayAutomationList = positivePayAutomationDao.getPositivePayAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString(), eorId);
			return positivePayAutomationList;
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
					filterParams.append(" AND ssn LIKE '%").append(filter.getValue()).append("%'");
				} else if ("invoiceGroupId".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%").append(filter.getValue()).append("%'");
				} else if ("checkAmount".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND checkAmount LIKE '%").append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(EMPTY_STRING);
		}
		return filterParams;
	}
	
	@Override
	public PositivePayAutomationFileDto generatePositivePayFile(List<PositivePayAutomationFileDto> positivePayFileData) throws Exception {
		
		PositivePayAutomationFileDto positivePayFileDto = new PositivePayAutomationFileDto();
		List<PaymentRecordUpdateDto> paymentList = new ArrayList<PaymentRecordUpdateDto>();
		PaymentRecordUpdateDto paymentRecordUpdateDto = new PaymentRecordUpdateDto();
		
		if (positivePayFileData != null) {
			
			String directoryName = environment.getProperty("PP_FILESERVER_OUTPATH");
			BufferedWriter bfw = null;
			BigDecimal totalChecksAmount = BigDecimal.ZERO;
			String positivePayHeaderRecord = EMPTY_STRING;
			String positivePayFooterRecord = EMPTY_STRING;
			boolean isSuccess = false; 
			File sourceFileName = null;
			Long sumOfCheckNumbers = 0L;
			
			PositivePayAutomationFileDto positivePayData = positivePayFileData.get(0);
			String uniqueFileName = (positivePayData.getEorId() == 1 ? "CAPS_POS_" : "PAI_POS_") + positivePayData.getEmployerBankAccountNumber() + UNDER_SCORE + positivePayData.getBankName().replace(EMPTY_SPACE, UNDER_SCORE) + UNDER_SCORE + sdf.format(new Date()) + ".txt";
			try {
				commonDao.saveScheduleJobLog((positivePayData.getCheckNumber() != null ? positivePayData.getCheckNumber()+"" : ""  ) , "posPay", "File writing initiated for file "+uniqueFileName );
				sourceFileName = new File(directoryName, uniqueFileName);
				bfw = new BufferedWriter(new FileWriter(sourceFileName.getCanonicalPath()));
				
				// Header Record 
				positivePayHeaderRecord = "DRS"
						+ "355" // Bank Number
						+ StringUtils.leftPad(positivePayData.getEmployerBankAccountNumber(), 12, STR_ZERO)
						+ yyyymmdd.format(new Date()); 					// + (1 + 8 + 1 + 44 + 236) blanks 
				
				bfw.write(StringUtils.rightPad(positivePayHeaderRecord, 316, EMPTY_STRING));
				bfw.write("\r\n");
				
				//Payee Detail Records
				for (PositivePayAutomationFileDto positivePayAutomationDto : positivePayFileData) {
					paymentRecordUpdateDto = new PaymentRecordUpdateDto();
					String positivePayFileRecord = StringUtils.leftPad(positivePayAutomationDto.getCheckNumber().toString(), 10, STR_ZERO)
							+ StringUtils.leftPad(positivePayAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP).abs().toString().replace(STR_PERIOD, EMPTY_STRING), 10, STR_ZERO)
							+ "355" // Bank Number
							+ StringUtils.leftPad(positivePayAutomationDto.getEmployerBankAccountNumber(), 12, STR_ZERO)
							+ mmddyyyy.format(positivePayAutomationDto.getCheckDate())
							+ (positivePayAutomationDto.getPaymentTypeIndication().equals("I") ? EMPTY_SPACE : HYPHEN)
							+ positivePayAutomationDto.getPayee();
					bfw.write(StringUtils.rightPad(positivePayFileRecord, 316, EMPTY_STRING));
					bfw.write("\r\n");
					totalChecksAmount = totalChecksAmount.add(positivePayAutomationDto.getCheckAmount().setScale(2, RoundingMode.HALF_UP));
					sumOfCheckNumbers = sumOfCheckNumbers + positivePayAutomationDto.getCheckNumber();
					paymentRecordUpdateDto.setCheckNumber(positivePayAutomationDto.getCheckNumber());
					paymentRecordUpdateDto.setPsPaymentId(positivePayAutomationDto.getPsPaymentId());
					paymentList.add(paymentRecordUpdateDto);
				}
				
				// Footer Record
				positivePayFooterRecord = "1EOF" 
						+ EMPTY_SPACE
						+ StringUtils.leftPad((positivePayFileData.size() + EMPTY_STRING), 5, STR_ZERO)
						+ StringUtils.leftPad((EMPTY_SPACE), 20, EMPTY_SPACE) 	//20 blank spaces
						+ StringUtils.leftPad(sumOfCheckNumbers.toString(), 10, STR_ZERO)
						+ StringUtils.leftPad(totalChecksAmount.toString().replace(STR_PERIOD, EMPTY_STRING), 10, STR_ZERO); 
				
				bfw.write(StringUtils.rightPad(positivePayFooterRecord, 316, EMPTY_STRING));
				isSuccess = true;
			} catch (IOException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				throw e;
				
			}finally {
				IOUtils.closeQuietly(bfw);
			}
			
/*			if (isSuccess) {
				// Send file to VL traders using SFTP
				try {
					sftpService.sendFile(environment.getProperty("POS_PAY_USER_NAME"),
							environment.getProperty("POS_PAY_USER_PASSWD"),
							environment.getProperty("VLTRADER_SFTP_URL"),
							Integer.parseInt(environment.getProperty("VLTRADER_SFTP_PORT")), 
							environment.getProperty("DD_DIRECTORY"), sourceFileName);
				} catch (Exception e) {
					isSuccess = false;
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}*/
/*
 * BufferedReader reader = new BufferedReader(new FileReader(sourceFileName));
 * int lines = 0; if (reader.readLine() != null) { lines++; }
 * positivePayFileDto.setLineCountInFile(lines) ;
 */
			if (isSuccess) {
				commonDao.saveScheduleJobLog((positivePayData.getCheckNumber() != null ? positivePayData.getCheckNumber()+"" : ""  ) , "posPay", "File writing completed for file "+ sourceFileName + " with size "+sourceFileName.length() );
				positivePayFileDto.setSize(sourceFileName.length());
				positivePayFileDto.setTotalChecksAmount(totalChecksAmount);
				positivePayFileDto.setGeneratedFileName(uniqueFileName);
				positivePayFileDto.setCheckCount(positivePayFileData.size());
				positivePayFileDto.setCheckNumbers(paymentList);
			} else {
				commonDao.saveScheduleJobLog((positivePayData.getCheckNumber() != null ? positivePayData.getCheckNumber()+"" : ""  ) , "posPay", "File writing failed "+sourceFileName  );

				positivePayFileDto = null;
			}
		}
		
		return positivePayFileDto;
	}

}
