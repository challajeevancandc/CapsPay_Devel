package com.capspay.dto.mastertax;

public class EmployeeStatistics {
    private char recordType;
    private String subType;
    private String payrollCode;
    private String field4;
    private String taxCode;
    private String field6;

    private int statistic1;
    private char statistic1Sign;
    private int statistic2;
    private char statistic2Sign;
    private int statistic3;
    private char statistic3Sign;
    private int statistic4;
    private char statistic4Sign;
    private int statistic5;
    private char statistic5Sign;
    private int statistic6;
    private char statistic6Sign;

    private String field19;

    // ===== Default constructor (same as C#) =====
    public EmployeeStatistics() {
        this.recordType = '5';
        this.subType = "01";
        this.payrollCode = "";
        this.clear();
    }

    // ===== Clear method =====
    public void clear() {
        this.field4 = "";
        this.taxCode = "";
        this.field6 = "";
        this.statistic1 = 0;
        this.statistic1Sign = '+';
        this.statistic2 = 0;
        this.statistic2Sign = '+';
        this.statistic3 = 0;
        this.statistic3Sign = '+';
        this.statistic4 = 0;
        this.statistic4Sign = '+';
        this.statistic5 = 0;
        this.statistic5Sign = '+';
        this.statistic6 = 0;
        this.statistic6Sign = '+';
        this.field19 = "";
    }

    // ===== Utility: fixed-length padding =====
    private String padRight(String value, int length) {
        if (value == null) value = "";
        return String.format("%-" + length + "s", value).substring(0, length);
    }

    private String padLeft(String value, int length) {
        if (value == null) value = "";
        return String.format("%" + length + "s", value).substring(0, length);
    }

    // ===== RTS line builder (like C# GetRecord) =====
    public String getRecord() {
        StringBuilder sb = new StringBuilder();
        sb.append(recordType);
        sb.append(padLeft(subType, 2));
        sb.append(padRight(payrollCode, 10));
        sb.append(padRight(field4, 2));
        sb.append(padRight(taxCode, 20));
        sb.append(padRight(field6, 31));

        sb.append(String.format("%013d", Math.abs(statistic1)));
        sb.append(statistic1Sign);
        sb.append(String.format("%013d", Math.abs(statistic2)));
        sb.append(statistic2Sign);
        sb.append(String.format("%013d", Math.abs(statistic3)));
        sb.append(statistic3Sign);
        sb.append(String.format("%013d", Math.abs(statistic4)));
        sb.append(statistic4Sign);
        sb.append(String.format("%013d", Math.abs(statistic5)));
        sb.append(statistic5Sign);
        sb.append(String.format("%013d", Math.abs(statistic6)));
        sb.append(statistic6Sign);

        sb.append(padRight(field19, 250));

        return sb.toString();
    }
}
