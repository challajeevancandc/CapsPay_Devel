package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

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

	@Autowired
	DirectDepositAutomationDao directDepositAutomationDao;
	
	@Autowired
	Environment environment;

	@Override
	public List<DirectDepositAutomationDto> getDirectDepositAutomationList(Integer bankId, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit, String filter) throws Exception {
		logger.info("DirectDepositAutomationServiceImpl -> getDirectDepositAutomationList");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationDao.getDirectDepositAutomationList(bankId, pageOffset, sortColumn, sortOrder, pageLimit, filterParams.toString());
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
			String uniqueFileName = directDepositData.get(0).getBankName().replace(" ", "_") + "_" + sdf.format(new Date()) + ".txt";
			String directoryName = environment.getProperty("DD_FILESERVER_OUTPATH");
			BufferedWriter bfw = null;
			BigDecimal totalChecksAmount = BigDecimal.ZERO;
			String checkNumbersSentToBank = EMPTY_STRING;
			
			try {
				bfw = new BufferedWriter(new FileWriter(new File(directoryName, uniqueFileName)));
				Integer i = 1;
				for (DirectDepositAutomationDto directDepositAutomationDto : directDepositData) {
					String directDepositRecord = "622"
							+ directDepositAutomationDto.getEmployeeBankRouteNumber() + directDepositAutomationDto.getEmployeeBankAccountNumber() + "\t" 
							+ StringUtils.leftPad(directDepositAutomationDto.getCheckAmount().toString().replace(".", ""), 10, "0")  + directDepositAutomationDto.getSsn() + "\t" 
							+ directDepositAutomationDto.getEmployeeName() + "\t" + directDepositAutomationDto.getEmployerBankRouteNumber() + StringUtils.leftPad(i.toString(), 7, "0");
					bfw.write(directDepositRecord);
					bfw.write("\r\n");
					totalChecksAmount = totalChecksAmount.add(directDepositAutomationDto.getCheckAmount());
					checkNumbersSentToBank = (StringUtils.isNotBlank(checkNumbersSentToBank) ? checkNumbersSentToBank + ", " : "") + directDepositAutomationDto.getCheckNumber();
					i++;
				}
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
