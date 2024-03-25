package com.capspay.model.batch;

import javax.persistence.*;
import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "ps_pay_sheet")
public class PaySheet implements Serializable {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Pay_Sheet_Id")
    private Long paySheetId;

    @Column(name = "Invoice_Group_Id")
    private Long invoiceGroupId;

    @Column(name = "Eor_Employee_Id")
    private Long eorEmployeeId;

    @Column(name = "Employee_Type_Id")
    private Integer employeeTypeId;

    @Column(name = "Pay_Date")
    private String payDate;

    @Column(name = "Pay_Year")
    private Integer payYear;

    @Column(name = "Pay_Year_Month")
    private Integer payYearMonth;

    @Column(name = "Pay_Period_D")
    private Integer payPeriodDay;

    @Column(name = "Pay_Period_W")
    private Integer payPeriodWeek;

    @Column(name = "Pay_Period_Bw")
    private Integer payPeriodBiWeek;

    @Column(name = "Pay_Period_Sm")
    private Integer payPeriodSemiMonth;

    @Column(name = "Pay_Period_M")
    private Integer payPeriodMonth;

    @Column(name = "Pay_Period_Q")
    private Integer payPeriodQuarter;

    @Column(name = "Pay_Period_Sa")
    private Integer payPeriodSemiAnnual;

    @Column(name = "Project_Employee_Id")
    private Integer projectEmployeeId;

    @Column(name = "Ssn")
    private String ssn;

    @Column(name = "Eor_Loan_Out_Corp_Id")
    private Integer eorLoanOutCorpId;

    @Column(name = "Is_Pay_To_Agent")
    private Integer isPayToAgent;

    @Column(name = "Agent_Id")
    private Integer agentId;

    @Column(name = "Pay_Frequency")
    private String payFrequency;

    @Column(name = "Last_Name")
    private String lastName;

    @Column(name = "First_Name")
    private String firstName;

    @Column(name = "Middle_Initial")
    private String middleInitial;

    @Column(name = "Payee")
    private String payee;

    @Column(name = "Eor_Employee_Address_Res_Id")
    private Long eorEmployeeAddressResidentId;

    @Column(name = "Eor_Employee_Address_Mail_Id")
    private Long eorEmployeeAddressMailId;

    @Column(name = "Eor_Employee_W4_fed_Id")
    private Long eorEmployeeW4federalId;

    @Column(name = "Net_Amount")
    private BigDecimal netAmount;

    @Column(name = "Expense_Check_Number")
    private Integer expenseCheckNumber;

    @Column(name = "Check_Number")
    private Integer checkNumber;

    @Column(name = "Is_Error")
    private Integer isError;

    @Column(name = "Is_Deleted")
    private Integer deleted;

    @Column(name = "Update_Count")
    private Integer updateCount;

    @Column(name = "Created_On")
    private String createDatetime;

    @Column(name = "Updated_On")
    private Date updateDatetime;

    @Column(name = "Updated_By")
    private Integer updateUser;

    @Column(name = "Is_Paper_Less")
    private String isPaperLess;

    @Column(name = "Is_Do_Not_Display_Checks")
    private Integer isDoNotDisplayChecks;

    @Column(name = "Pay_Sheet_Reprint_Id")
    private Long paySheetReprintId;

    @Column(name = "State_W4_Effective_Date")
    private Date stateW4EffectiveDate;

    @Column(name = "Check_Memo")
    private String checkMemo;

    @Column(name = "ECAD")
    private Date isECAD;

    @Column(name = "File_Reference_Id")
    private String fileReferenceId;

    @Column(name = "Fms_File_Uploaded_On")
    private Date fmsFileUploadedOn;

    @Column(name = "Is_Override")
    private Integer isOverride;

    @Column(name = "FMS_Upload_Initiated_On")
    private Date fmsUploadInitiatedOn;

    @Column(name = "Report_Id")
    private Integer reportId;

    @Column(name = "Report_Group_Id")
    private Integer reportGroupId;

    public Long getPaySheetId() {
        return paySheetId;
    }

    public void setPaySheetId(Long paySheetId) {
        this.paySheetId = paySheetId;
    }

    public Long getInvoiceGroupId() {
        return invoiceGroupId;
    }

    public void setInvoiceGroupId(Long invoiceGroupId) {
        this.invoiceGroupId = invoiceGroupId;
    }

    public Long getEorEmployeeId() {
        return eorEmployeeId;
    }

    public void setEorEmployeeId(Long eorEmployeeId) {
        this.eorEmployeeId = eorEmployeeId;
    }

    public Integer getEmployeeTypeId() {
        return employeeTypeId;
    }

    public void setEmployeeTypeId(Integer employeeTypeId) {
        this.employeeTypeId = employeeTypeId;
    }

    public String getPayDate() {
        return payDate;
    }

    public void setPayDate(String payDate) {
        this.payDate = payDate;
    }

    public Integer getPayYear() {
        return payYear;
    }

    public void setPayYear(Integer payYear) {
        this.payYear = payYear;
    }

    public Integer getPayYearMonth() {
        return payYearMonth;
    }

    public void setPayYearMonth(Integer payYearMonth) {
        this.payYearMonth = payYearMonth;
    }

    public Integer getPayPeriodDay() {
        return payPeriodDay;
    }

    public void setPayPeriodDay(Integer payPeriodDay) {
        this.payPeriodDay = payPeriodDay;
    }

    public Integer getPayPeriodWeek() {
        return payPeriodWeek;
    }

    public void setPayPeriodWeek(Integer payPeriodWeek) {
        this.payPeriodWeek = payPeriodWeek;
    }

    public Integer getPayPeriodBiWeek() {
        return payPeriodBiWeek;
    }

    public void setPayPeriodBiWeek(Integer payPeriodBiWeek) {
        this.payPeriodBiWeek = payPeriodBiWeek;
    }

    public Integer getPayPeriodSemiMonth() {
        return payPeriodSemiMonth;
    }

    public void setPayPeriodSemiMonth(Integer payPeriodSemiMonth) {
        this.payPeriodSemiMonth = payPeriodSemiMonth;
    }

    public Integer getPayPeriodMonth() {
        return payPeriodMonth;
    }

    public void setPayPeriodMonth(Integer payPeriodMonth) {
        this.payPeriodMonth = payPeriodMonth;
    }

    public Integer getPayPeriodQuarter() {
        return payPeriodQuarter;
    }

    public void setPayPeriodQuarter(Integer payPeriodQuarter) {
        this.payPeriodQuarter = payPeriodQuarter;
    }

    public Integer getPayPeriodSemiAnnual() {
        return payPeriodSemiAnnual;
    }

    public void setPayPeriodSemiAnnual(Integer payPeriodSemiAnnual) {
        this.payPeriodSemiAnnual = payPeriodSemiAnnual;
    }

    public Integer getProjectEmployeeId() {
        return projectEmployeeId;
    }

    public void setProjectEmployeeId(Integer projectEmployeeId) {
        this.projectEmployeeId = projectEmployeeId;
    }

    public String getSsn() {
        return ssn;
    }

    public void setSsn(String ssn) {
        this.ssn = ssn;
    }

    public Integer getEorLoanOutCorpId() {
        return eorLoanOutCorpId;
    }

    public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
        this.eorLoanOutCorpId = eorLoanOutCorpId;
    }

    public Integer getIsPayToAgent() {
        return isPayToAgent;
    }

    public void setIsPayToAgent(Integer isPayToAgent) {
        this.isPayToAgent = isPayToAgent;
    }

    public Integer getAgentId() {
        return agentId;
    }

    public void setAgentId(Integer agentId) {
        this.agentId = agentId;
    }

    public String getPayFrequency() {
        return payFrequency;
    }

    public void setPayFrequency(String payFrequency) {
        this.payFrequency = payFrequency;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getMiddleInitial() {
        return middleInitial;
    }

    public void setMiddleInitial(String middleInitial) {
        this.middleInitial = middleInitial;
    }

    public String getPayee() {
        return payee;
    }

    public void setPayee(String payee) {
        this.payee = payee;
    }

    public Long getEorEmployeeAddressResidentId() {
        return eorEmployeeAddressResidentId;
    }

    public void setEorEmployeeAddressResidentId(Long eorEmployeeAddressResidentId) {
        this.eorEmployeeAddressResidentId = eorEmployeeAddressResidentId;
    }

    public Long getEorEmployeeAddressMailId() {
        return eorEmployeeAddressMailId;
    }

    public void setEorEmployeeAddressMailId(Long eorEmployeeAddressMailId) {
        this.eorEmployeeAddressMailId = eorEmployeeAddressMailId;
    }

    public Long getEorEmployeeW4federalId() {
        return eorEmployeeW4federalId;
    }

    public void setEorEmployeeW4federalId(Long eorEmployeeW4federalId) {
        this.eorEmployeeW4federalId = eorEmployeeW4federalId;
    }

    public BigDecimal getNetAmount() {
        return netAmount;
    }

    public void setNetAmount(BigDecimal netAmount) {
        this.netAmount = netAmount;
    }

    public Integer getExpenseCheckNumber() {
        return expenseCheckNumber;
    }

    public void setExpenseCheckNumber(Integer expenseCheckNumber) {
        this.expenseCheckNumber = expenseCheckNumber;
    }

    public Integer getCheckNumber() {
        return checkNumber;
    }

    public void setCheckNumber(Integer checkNumber) {
        this.checkNumber = checkNumber;
    }

    public Integer getIsError() {
        return isError;
    }

    public void setIsError(Integer isError) {
        this.isError = isError;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

    public String getCreateDatetime() {
        return createDatetime;
    }

    public void setCreateDatetime(String createDatetime) {
        this.createDatetime = createDatetime;
    }

    public Date getUpdateDatetime() {
        return updateDatetime;
    }

    public void setUpdateDatetime(Date updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public String getIsPaperLess() {
        return isPaperLess;
    }

    public void setIsPaperLess(String isPaperLess) {
        this.isPaperLess = isPaperLess;
    }

    public Integer getIsDoNotDisplayChecks() {
        return isDoNotDisplayChecks;
    }

    public void setIsDoNotDisplayChecks(Integer isDoNotDisplayChecks) {
        this.isDoNotDisplayChecks = isDoNotDisplayChecks;
    }

    public Long getPaySheetReprintId() {
        return paySheetReprintId;
    }

    public void setPaySheetReprintId(Long paySheetReprintId) {
        this.paySheetReprintId = paySheetReprintId;
    }

    public Date getStateW4EffectiveDate() {
        return stateW4EffectiveDate;
    }

    public void setStateW4EffectiveDate(Date stateW4EffectiveDate) {
        this.stateW4EffectiveDate = stateW4EffectiveDate;
    }

    public String getCheckMemo() {
        return checkMemo;
    }

    public void setCheckMemo(String checkMemo) {
        this.checkMemo = checkMemo;
    }

    public Date getIsECAD() {
        return isECAD;
    }

    public void setIsECAD(Date isECAD) {
        this.isECAD = isECAD;
    }

    public String getFileReferenceId() {
        return fileReferenceId;
    }

    public void setFileReferenceId(String fileReferenceId) {
        this.fileReferenceId = fileReferenceId;
    }

    public Date getFmsFileUploadedOn() {
        return fmsFileUploadedOn;
    }

    public void setFmsFileUploadedOn(Date fmsFileUploadedOn) {
        this.fmsFileUploadedOn = fmsFileUploadedOn;
    }

    public Integer getIsOverride() {
        return isOverride;
    }

    public void setIsOverride(Integer isOverride) {
        this.isOverride = isOverride;
    }

    public Date getFmsUploadInitiatedOn() {
        return fmsUploadInitiatedOn;
    }

    public void setFmsUploadInitiatedOn(Date fmsUploadInitiatedOn) {
        this.fmsUploadInitiatedOn = fmsUploadInitiatedOn;
    }

    public Integer getReportId() {
        return reportId;
    }

    public void setReportId(Integer reportId) {
        this.reportId = reportId;
    }

    public Integer getReportGroupId() {
        return reportGroupId;
    }

    public void setReportGroupId(Integer reportGroupId) {
        this.reportGroupId = reportGroupId;
    }
}
