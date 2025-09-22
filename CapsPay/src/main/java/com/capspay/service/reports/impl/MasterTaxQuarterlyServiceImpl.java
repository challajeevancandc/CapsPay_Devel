package com.capspay.service.reports.impl;

import com.capspay.dao.reports.MasterTaxDao;
import com.capspay.dto.mastertax.EmployeeMaster;
import com.capspay.dto.mastertax.EmployeeWage;
import com.capspay.dto.mastertax.FileHeader;
import com.capspay.dto.mastertax.FileTrailer;
import com.capspay.dto.mastertax.PayrollHeader;
import com.capspay.dto.mastertax.PayrollTrailer;
import com.capspay.dto.mastertax.ReconciliationAmounts;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;
import com.capspay.service.redis.RedisService;
import com.capspay.service.reports.MasterTaxQuarterlyService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.BufferedWriter;
import java.io.FileWriter;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;
import java.util.ResourceBundle;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;


@Service
public class MasterTaxQuarterlyServiceImpl implements MasterTaxQuarterlyService {

    private static final Logger logger = LoggerFactory.getLogger(MasterTaxQuarterlyServiceImpl.class);
    private static final String MASTER_TAX_QUARTERLY_TAX_KEY = "masterTaxQuarterlyTax";
    private final MasterTaxDao masterTaxDao;
    private final ExecutorService executor;
    private final RedisService redisService;
    private final EmailService emailService;
    private final int TIME_TO_LIVE_IN_MINUTES = 60;

    @Autowired
    Environment environment;


    public MasterTaxQuarterlyServiceImpl(MasterTaxDao masterTaxDao,
                                         @Qualifier("masterTaxExecutor") ExecutorService executor,
                                         RedisService redisService,
                                         EmailService emailService) {
        this.masterTaxDao = masterTaxDao;
        this.executor = executor;
        this.redisService = redisService;
        this.emailService = emailService;
    }


    private void emailUser(String toEmail, String subject, String message) {
        String ccAddresses = "";
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        String environmentName = "";
        if (!"PROD".equals(serverEnvironment)) {
            environmentName = " in " + serverEnvironment;
        }
        subject = subject + environmentName;
        emailService.sendEmail(toEmail, ccAddresses, subject, message);
    }


    @Transactional(rollbackFor = Exception.class)
    @Override
    public void executeAndNotify(String startDate) {
        QuarterlyTaxParamsDto cmd =  new QuarterlyTaxParamsDto();
        cmd.setEmail(null);
        cmd.setStartDate(DateUtil.getStartOfDay(startDate));
        cmd.setEndDate(null);
        cmd.setUserId(null);

        boolean success = masterTaxDao.runProceduresAndNotify(cmd);

        if (success) {
            emailUser(environment.getProperty("CAPSPAY_DEV_EMAIL"),
                    "orchestrateEtl quarterly master tax step 1 is complete",
                    "step 1 is complete. please run step 2 'Create RTS Files'");
        } else {
            emailUser(environment.getProperty("CAPSPAY_DEV_EMAIL"),
                    "Stored Procedure Execution Failed",
                    "One or more stored procedures failed. Please check logs.");
        }
    }

    @Override
    public void generateRtsFile(LocalDate startDate, LocalDate endDate, String outputPath) throws IOException {
        try (BufferedWriter writer = new BufferedWriter(new FileWriter(outputPath))) {

            // === File Header (100) ===
            FileHeader header = masterTaxDao.getFileHeaderDetails(startDate, endDate);
            /*sqlSessionTemplate.selectOne("RtsMapper.getFileHeader",
                    Map.of("company", company, "startDate", startDate, "endDate", endDate));*/
            writer.write(header.getRecord());
            writer.newLine();

            // === Payroll Header (200) ===
            PayrollHeader payrollHeader = masterTaxDao.getPayrollHeaderDetails(startDate, endDate);
                  /*  sqlSessionTemplate.selectOne("RtsMapper.getPayrollHeader",
                    Map.of("company", company, "endDate", endDate));*/
            writer.write(payrollHeader.getRecord());
            writer.newLine();

            // === Federal 500 ===
            List<ReconciliationAmounts> fedTaxes = masterTaxDao.getReconciliationAmountsDetails(startDate, endDate);
//                    sqlSessionTemplate.selectList("RtsMapper.getFederalTaxInfo", Map.of("startDate", startDate, "endDate", endDate, "company", company));
            for (ReconciliationAmounts rec : fedTaxes) {
                writer.write(rec.getRecord());
                writer.newLine();
            }

            // === State 500 ===
            List<ReconciliationAmounts> stateTaxes = masterTaxDao.getStateTaxQueryByState(startDate);
                    //sqlSessionTemplate.selectList("RtsMapper.getStateTaxInfo", Map.of("startDate", startDate, "endDate", endDate, "company", company));
            for (ReconciliationAmounts rec : stateTaxes) {
                writer.write(rec.getRecord());
                writer.newLine();
            }

            // === Employee Master 600 ===
            List<EmployeeMaster> employees = masterTaxDao.EmployeeMasterListByState(startDate);
                    // sqlSessionTemplate.selectList("RtsMapper.getEmployeeMaster", Map.of("startDate", startDate, "endDate", endDate, "company", company));
            for (EmployeeMaster emp : employees) {
                writer.write(emp.getRecord());
                writer.newLine();
            }


            // === Employee Wages 601 ===
            List<EmployeeWage> wages = masterTaxDao.EmployeeQuarterlyWageLocalByState(startDate);
                    // sqlSessionTemplate.selectList("RtsMapper.getEmployeeWages", Map.of("startDate", startDate, "endDate", endDate, "company", company));
            for (EmployeeWage wage : wages) {
                writer.write(wage.getRecord());
                writer.newLine();
            }

            // === Payroll Trailer (800) ===
            PayrollTrailer pt = new PayrollTrailer();
            // pt.setPayrollCode(company);
            // pt.setRecordCount(employees.size() + wages.size() + fedTaxes.size() + stateTaxes.size() + 2);
            writer.write(pt.getRecord());
            writer.newLine();

            // === File Trailer (900) ===
            FileTrailer ft = new FileTrailer();
            ft.setRecordCount(employees.size() + wages.size() + fedTaxes.size() + stateTaxes.size() + 4);
            writer.write(ft.getRecord());
            writer.newLine();

        }

    }

    @Override
    public List<String> getSymmetryStateList() {
        return masterTaxDao.getSymmetryStateList();
    }
}