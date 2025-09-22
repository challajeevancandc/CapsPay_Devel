package com.capspay.dao.reports;

import com.capspay.dto.mastertax.EmployeeMaster;
import com.capspay.dto.mastertax.EmployeeWage;
import com.capspay.dto.mastertax.FileHeader;
import com.capspay.dto.mastertax.PayrollHeader;
import com.capspay.dto.mastertax.ReconciliationAmounts;
import com.capspay.dto.reports.QuarterlyTaxParamsDto;

import java.time.LocalDate;
import java.util.List;

public interface MasterTaxDao {

   /* void generateMTQuarterlyRTSDDL(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSFUIStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSLocalStats(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIWages(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUIWagesYTD(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSNYSUIWagesYTD(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUI600(QuarterlyTaxParamsDto params);

    void loadMTQuarterlyRTSSUI601(QuarterlyTaxParamsDto params);
*/
    List<String> getSymmetryStateList();

    boolean runProceduresAndNotify(QuarterlyTaxParamsDto cmd);

    FileHeader getFileHeaderDetails(LocalDate startDate, LocalDate endDate);

    PayrollHeader getPayrollHeaderDetails(LocalDate startDate, LocalDate endDate);

    List<ReconciliationAmounts> getReconciliationAmountsDetails(LocalDate startDate, LocalDate endDate);

    List<ReconciliationAmounts> getStateTaxQueryByState(LocalDate startDate);

    List<EmployeeMaster> EmployeeMasterListByState(LocalDate startDate);

    List<EmployeeWage> EmployeeQuarterlyWageLocalByState(LocalDate startDate);
}
