package com.capspay.utils.reports;

import java.util.ArrayList;
import java.util.List;

public class ExcelRowData {
	List<ExcelColumnData> excelColumnDataList = new ArrayList<ExcelColumnData>();

	public List<ExcelColumnData> getExcelColumnDataList() {
		return excelColumnDataList;
	}

	public void setExcelColumnDataList(List<ExcelColumnData> excelColumnDataList) {
		this.excelColumnDataList = excelColumnDataList;
	}

}
