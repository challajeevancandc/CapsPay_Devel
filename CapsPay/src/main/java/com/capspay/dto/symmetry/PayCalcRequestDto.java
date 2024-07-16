package com.capspay.dto.symmetry;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

import java.math.BigDecimal;
import java.util.List;
@JsonRootName(value = "PayCalcRequest")
public class PayCalcRequestDto {
    private List<PayCalc> payCalc;

    public List<PayCalc> getPayCalc() {
        return payCalc;
    }

    public void setPayCalc(List<PayCalc> payCalc) {
        this.payCalc = payCalc;
    }
    public static class PayCalc {
        private String employeeID;
        private PayrollRunParameters payrollRunParameters;
        private List<Wage> wages;
        private List<TaxJurisdictionParm> taxJurisdictionParms;


        public String getEmployeeID() {
            return employeeID;
        }

        public void setEmployeeID(String employeeID) {
            this.employeeID = employeeID;
        }

        public PayrollRunParameters getPayrollRunParameters() {
            return payrollRunParameters;
        }

        public void setPayrollRunParameters(PayrollRunParameters payrollRunParameters) {
            this.payrollRunParameters = payrollRunParameters;
        }

        public List<Wage> getWages() {
            return wages;
        }

        public void setWages(List<Wage> wages) {
            this.wages = wages;
        }

        public List<TaxJurisdictionParm> getTaxJurisdictionParms() {
            return taxJurisdictionParms;
        }

        public void setTaxJurisdictionParms(List<TaxJurisdictionParm> taxJurisdictionParms) {
            this.taxJurisdictionParms = taxJurisdictionParms;
        }
    }

    public static class PayrollRunParameters {
        private int payPeriodsPerYear;
        private int payPeriodNumber;
        private String payDate;


        public int getPayPeriodsPerYear() {
            return payPeriodsPerYear;
        }

        public void setPayPeriodsPerYear(int payPeriodsPerYear) {
            this.payPeriodsPerYear = payPeriodsPerYear;
        }

        public int getPayPeriodNumber() {
            return payPeriodNumber;
        }

        public void setPayPeriodNumber(int payPeriodNumber) {
            this.payPeriodNumber = payPeriodNumber;
        }

        public String getPayDate() {
            return payDate;
        }

        public void setPayDate(String payDate) {
            this.payDate = payDate;
        }
    }

    public static class Wage {
        private String locationCode;
        private String wageType;
        private String calcMethodRegularWages;
        private String calcMethodSupplementalWages;
        private BigDecimal hours;
        private BigDecimal grossWages;
        private BigDecimal qtdWages;
        private BigDecimal mtdWages;
        private BigDecimal ytdWages;
        private boolean hasNexus;


        public String getLocationCode() {
            return locationCode;
        }

        public void setLocationCode(String locationCode) {
            this.locationCode = locationCode;
        }

        public String getWageType() {
            return wageType;
        }

        public void setWageType(String wageType) {
            this.wageType = wageType;
        }

        public String getCalcMethodRegularWages() {
            return calcMethodRegularWages;
        }

        public void setCalcMethodRegularWages(String calcMethodRegularWages) {
            this.calcMethodRegularWages = calcMethodRegularWages;
        }

        public String getCalcMethodSupplementalWages() {
            return calcMethodSupplementalWages;
        }

        public void setCalcMethodSupplementalWages(String calcMethodSupplementalWages) {
            this.calcMethodSupplementalWages = calcMethodSupplementalWages;
        }

        public BigDecimal getHours() {
            return hours;
        }

        public void setHours(BigDecimal hours) {
            this.hours = hours;
        }

        public BigDecimal getGrossWages() {
            return grossWages;
        }

        public void setGrossWages(BigDecimal grossWages) {
            this.grossWages = grossWages;
        }

        public BigDecimal getQtdWages() {
            return qtdWages;
        }

        public void setQtdWages(BigDecimal qtdWages) {
            this.qtdWages = qtdWages;
        }

        public BigDecimal getMtdWages() {
            return mtdWages;
        }

        public void setMtdWages(BigDecimal mtdWages) {
            this.mtdWages = mtdWages;
        }

        public BigDecimal getYtdWages() {
            return ytdWages;
        }

        public void setYtdWages(BigDecimal ytdWages) {
            this.ytdWages = ytdWages;
        }

        public boolean isHasNexus() {
            return hasNexus;
        }

        public void setHasNexus(boolean hasNexus) {
            this.hasNexus = hasNexus;
        }
    }

    public static class TaxJurisdictionParm {
        private String uniqueTaxID;
        private String locationCode;
        private boolean isExempt;
        private boolean isResident;
        private double periodWH;
        private double mtdWH;
        private double qtdWH;
        private double ytdWH;
        private String roundResult;
        private boolean autoAdjust;
        private double overrideRate;
        private double overrideWageBase;
        private boolean hasNonResCertificate;
        private List<MiscParameter> miscParameters;


        public String getUniqueTaxID() {
            return uniqueTaxID;
        }

        public void setUniqueTaxID(String uniqueTaxID) {
            this.uniqueTaxID = uniqueTaxID;
        }

        public String getLocationCode() {
            return locationCode;
        }

        public void setLocationCode(String locationCode) {
            this.locationCode = locationCode;
        }
        @JsonProperty("isExempt")
        public boolean isExempt() {
            return isExempt;
        }
        @JsonProperty("isExempt")
        public void setExempt(boolean exempt) {
            isExempt = exempt;
        }
        @JsonProperty("isResident")
        public boolean isResident() {
            return isResident;
        }
        @JsonProperty("isResident")
        public void setResident(boolean resident) {
            isResident = resident;
        }

        public double getPeriodWH() {
            return periodWH;
        }

        public void setPeriodWH(double periodWH) {
            this.periodWH = periodWH;
        }

        public double getMtdWH() {
            return mtdWH;
        }

        public void setMtdWH(double mtdWH) {
            this.mtdWH = mtdWH;
        }

        public double getQtdWH() {
            return qtdWH;
        }

        public void setQtdWH(double qtdWH) {
            this.qtdWH = qtdWH;
        }

        public double getYtdWH() {
            return ytdWH;
        }

        public void setYtdWH(double ytdWH) {
            this.ytdWH = ytdWH;
        }

        public String getRoundResult() {
            return roundResult;
        }

        public void setRoundResult(String roundResult) {
            this.roundResult = roundResult;
        }

        public boolean isAutoAdjust() {
            return autoAdjust;
        }

        public void setAutoAdjust(boolean autoAdjust) {
            this.autoAdjust = autoAdjust;
        }

        public double getOverrideRate() {
            return overrideRate;
        }

        public void setOverrideRate(double overrideRate) {
            this.overrideRate = overrideRate;
        }

        public double getOverrideWageBase() {
            return overrideWageBase;
        }

        public void setOverrideWageBase(double overrideWageBase) {
            this.overrideWageBase = overrideWageBase;
        }

        public boolean isHasNonResCertificate() {
            return hasNonResCertificate;
        }

        public void setHasNonResCertificate(boolean hasNonResCertificate) {
            this.hasNonResCertificate = hasNonResCertificate;
        }

        public List<MiscParameter> getMiscParameters() {
            return miscParameters;
        }

        public void setMiscParameters(List<MiscParameter> miscParameters) {
            this.miscParameters = miscParameters;
        }
    }

    public static class MiscParameter {
        private String parmName;
        private String parmValue;


        public String getParmName() {
            return parmName;
        }

        public void setParmName(String parmName) {
            this.parmName = parmName;
        }

        public String getParmValue() {
            return parmValue;
        }

        public void setParmValue(String parmValue) {
            this.parmValue = parmValue;
        }
    }
}
