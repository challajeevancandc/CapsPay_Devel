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
import java.util.ResourceBundle;

import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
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
				if ("checkNumber".equals(filter.getProperty())) {
					filterParams.append(" AND checkNumber LIKE '%" + filter.getValue() + "%'");
				} else if ("employeeName".equals(filter.getProperty())) {
					filterParams.append(" AND employeeName LIKE '%" + filter.getValue() + "%'");
				} else if ("ssn".equals(filter.getProperty())) {
					filterParams.append(" AND ssn LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceGroupId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%" + filter.getValue() + "%'");
				} else if ("checkAmount".equals(filter.getProperty())) {
					filterParams.append(" AND checkAmount LIKE '%" + filter.getValue() + "%'");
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
		if (!sourceFileName.exists()) {
			throw new IOException("File doesn't exist");
		} else if(sourceFileName.exists()&& sourceFileName.length()==0) {
			throw new IOException("File  exist but no data in it ");
		}
				isSuccess = true;
			} catch (IOException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
				Date date = new Date();
				String email = "ravi.maddoju@castandcrew.com"; //environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_EMAIL");
				String ccEmail = "sasealu@capspayroll.com";//environment.getProperty("DD_POS_SCHEDULE_NOTIFICATION_CC_EMAIL");
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				String serverEnvironment = resource.getString("serverEnvironment");
				String enivironment = "";
				if(!"PROD".equals(serverEnvironment)) {
					enivironment = serverEnvironment;
				}
				String subject = "Error : Positive Pay Files generated with no data "+ enivironment + "" + format.format(date) ;
				String message = sourceFileName+" has no data in it";
				emailService.sendEmail(email, ccEmail, subject, message);
				
			}
			catch(Exception e){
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
			
			if (isSuccess) {
				positivePayFileDto.setTotalChecksAmount(totalChecksAmount);
				positivePayFileDto.setGeneratedFileName(uniqueFileName);
				positivePayFileDto.setCheckCount(positivePayFileData.size());
				positivePayFileDto.setCheckNumbers(paymentList);
			} else {
				positivePayFileDto = null;
			}
		}
		
		return positivePayFileDto;
	}

}
