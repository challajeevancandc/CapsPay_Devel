package com.capspay.dto.reports;

import lombok.Data;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

@Data
public class HotBudgetDto {
    private String timecardHeaderId = EMPTY_STRING;
    private String aicpCode = EMPTY_STRING;
    private String employeeName = EMPTY_STRING;
    private String po = EMPTY_STRING;
    private String pAndW = EMPTY_STRING;
    private String otBasedOnHrs = EMPTY_STRING;
    private String numDays = EMPTY_STRING;
    private String dailyRate = EMPTY_STRING;
    private String ot150Hrs = EMPTY_STRING;
    private String ot200Hrs = EMPTY_STRING;
    private String ot250Hrs = EMPTY_STRING;
    private String ot300Hrs = EMPTY_STRING;
    private String miscTax = EMPTY_STRING;
    private String miscNonTax = EMPTY_STRING;
    private String lineCodeDescription = EMPTY_STRING;
    private String fringe1Total = EMPTY_STRING;
    private String fringe2Total = EMPTY_STRING;
    private String fringe1Percentage = EMPTY_STRING;
    private String fringe2Percentage = EMPTY_STRING;
}
