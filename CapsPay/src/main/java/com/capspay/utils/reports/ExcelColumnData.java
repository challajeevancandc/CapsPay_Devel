package com.capspay.utils.reports;

import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelStyleTypeEnum;

public class ExcelColumnData {

	String columnValue;

	ExcelStyleTypeEnum styleType;

	ExcelColumnDataTypeEnum dataType;

	public String getColumnValue() {
		return columnValue;
	}

	public void setColumnValue(String columnValue) {
		this.columnValue = columnValue;
	}

	public ExcelStyleTypeEnum getStyleType() {
		return styleType;
	}

	public void setStyleType(ExcelStyleTypeEnum styleType) {
		this.styleType = styleType;
	}

	public ExcelColumnDataTypeEnum getDataType() {
		return dataType;
	}

	public void setDataType(ExcelColumnDataTypeEnum dataType) {
		this.dataType = dataType;
	}

}
