package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.UNDER_SCORE;
import static com.capspay.utils.ApplicationConstants.STR_PERIOD;
import static com.capspay.utils.ApplicationConstants.STR_COMMA_SPACE;



import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.DirectDepositAutomationDao;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Transactional
@Service(value = "directDepositAutomationService")
public class DirectDepositAutomationServiceImpl implements DirectDepositAutomationService {

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationServiceImpl.class);
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd_HH_mm_ss");
	SimpleDateFormat yymmddhhmm = new SimpleDateFormat("yyMMddHHmm");
	SimpleDateFormat yymmdd = new SimpleDateFormat("yyMMdd");

	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao;
	
	@Autowired
	Environment environment;

	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter, Integer eorId) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getDirectDepositAutomationList");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString(), eorId);
			return directDepositAutomationList;
		} catch (Exception e) {
			e.printStackTrace();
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
				} else if ("amCustomerNumber".equals(filter.getProperty())) {
					filterParams.append(" AND amCustomerNumber LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceGroupId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceGroupId LIKE '%" + filter.getValue() + "%'");
				} else if ("invoiceId".equals(filter.getProperty())) {
					filterParams.append(" AND invoiceId LIKE '%" + filter.getValue() + "%'");
				} else if ("batchId".equals(filter.getProperty())) {
					filterParams.append(" AND batchId LIKE '%" + filter.getValue() + "%'");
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
	public DirectDepositAutomationDto generateDDFile(List<DirectDepositAutomationDto> directDepositData) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> generateDDFile");
		
		DirectDepositAutomationDto directDepositAutomation = new DirectDepositAutomationDto();
		if (directDepositData != null) {
			String uniqueFileName = directDepositData.get(0).getBankName().replace(EMPTY_SPACE, UNDER_SCORE) + UNDER_SCORE + sdf.format(new Date()) + ".txt";
			String directoryName = environment.getProperty("DD_FILESERVER_OUTPATH");
			DirectDepositAutomationDto ddInfo = directDepositData.get(0);
			BufferedWriter bfw = null;
			BigDecimal totalChecksAmount = BigDecimal.ZERO;
			String checkNumbersSentToBank = EMPTY_STRING;
			String directDepositRecordHeaderLine1 = EMPTY_STRING;
			String directDepositRecordHeaderLine2 = EMPTY_STRING;
			/*String directDepositRecordFooterLine1 = EMPTY_STRING;
			String directDepositRecordFooterLine2 = EMPTY_STRING;
			String directDepositRecordFooterLine3 = EMPTY_STRING;*/
			
			try {
				bfw = new BufferedWriter(new FileWriter(new File(directoryName, uniqueFileName)));
				Integer i = 1;
				
				directDepositRecordHeaderLine1 = "101" + StringUtils.leftPad(ddInfo.getAchFileHeaderImmediateDestination(), 10, EMPTY_STRING)
						+ StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateOrigin(), 10, EMPTY_STRING) + yymmddhhmm.format(new Date()) + "A094101" + StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateDestinationName().toUpperCase(), 23, EMPTY_STRING)
						+ StringUtils.rightPad(ddInfo.getAchFileHeaderImmediateOriginName(), 23, EMPTY_STRING);

				directDepositRecordHeaderLine2 = ddInfo.getAchBatchHeaderRecordType()
						+ ddInfo.getAchBatchHeaderServiceClassCode()
						+ "    "
						+ StringUtils.leftPad(ddInfo.getAchBatchHeaderCompanyName(), 16, EMPTY_STRING)
						+ StringUtils.leftPad(ddInfo.getAchBatchHeaderDiscretionaryData(), 16, EMPTY_STRING)
						+ ddInfo.getAchBatchHeaderCompanyId() + ddInfo.getAchBatchHeaderStandardEntryClassCode()
						+ ddInfo.getAchBatchHeaderCompanyEntryDescription() + yymmdd.format(new Date())
						+ yymmdd.format(ddInfo.getEffectiveDate()) + "    1"
						+ "07192328"/*ddInfo.getAchBatchHeaderImmediateOriginDfi()*/ + "0000001";
				
				// Write header lines to File
				bfw.write(StringUtils.rightPad(directDepositRecordHeaderLine1, 94, EMPTY_STRING));
				bfw.write("\r\n");
				bfw.write(StringUtils.rightPad(directDepositRecordHeaderLine2, 94, EMPTY_STRING));
				bfw.write("\r\n");
				
				// write data to file
				for (DirectDepositAutomationDto directDepositAutomationDto : directDepositData) {
					String directDepositRecord = directDepositAutomationDto.getAchEntryDetailRecordType() //6
							+ directDepositAutomationDto.getTransactionCode()
							+ directDepositAutomationDto.getEmployeeBankRouteNumber()
							+ StringUtils.rightPad(directDepositAutomationDto.getEmployeeBankAccountNumber(), 17, EMPTY_STRING)
							+ StringUtils.leftPad(directDepositAutomationDto.getCheckAmount().toString().replace(STR_PERIOD, EMPTY_STRING),10, "0")
							+ StringUtils.rightPad(directDepositAutomationDto.getSsn(), 15, EMPTY_STRING)
							+ StringUtils.rightPad(directDepositAutomationDto.getEmployeeName(), 22, EMPTY_STRING) + "  0"
							+ "07192328"/*directDepositAutomationDto.getAchBatchHeaderImmediateOriginDfi()*/
							+ StringUtils.leftPad(i.toString(), 7, "0");
					bfw.write(StringUtils.rightPad(directDepositRecord, 94, EMPTY_STRING));
					bfw.write("\r\n");
					totalChecksAmount = totalChecksAmount.add(directDepositAutomationDto.getCheckAmount());
					checkNumbersSentToBank = (StringUtils.isNotBlank(checkNumbersSentToBank) ? checkNumbersSentToBank + STR_COMMA_SPACE : EMPTY_STRING)+ directDepositAutomationDto.getCheckNumber();
					i++;
				}
				
				//TODO: Write footer lines to File
				
			} catch (IOException e) {
				e.printStackTrace();
			} finally {
				IOUtils.closeQuietly(bfw);
			}
			directDepositAutomation.setTotalChecksAmount(totalChecksAmount);
			directDepositAutomation.setGeneratedFileName(uniqueFileName);
			directDepositAutomation.setCheckCount(directDepositData.size());
			directDepositAutomation.setCheckNumbersSentToBank(checkNumbersSentToBank);
		}
		
		return directDepositAutomation;
	}

	@Override
	public void updateChecksAsSentToBank(String checkNumbersSentToBank) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> updateChecksAsSentToBank");
		directDepositAutomationDao.updateChecksAsSentToBank(checkNumbersSentToBank);
	}
}
