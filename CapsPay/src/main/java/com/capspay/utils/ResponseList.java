package com.capspay.utils;

import java.io.Serializable;
import java.math.BigDecimal;

/*public class ResponseList {

 public static Map<String, Object> mapOK(List<ContractDto> contracts,
 Integer total) {

 Map<String, Object> modelMap = new HashMap<String, Object>(3);
 modelMap.put("total", total);
 modelMap.put("data", contracts);
 modelMap.put("success", true);

 return modelMap;
 }
 }*/

public class ResponseList<T> implements Serializable {

	private static final long serialVersionUID = -4158159925454762051L;

	private Integer total;
	private BigDecimal invoiceTotal;
	private BigDecimal payrollTotal;
	private T data;
	private Boolean success;

	public ResponseList(T data, Integer total, Boolean success) {
		this.data = data;
		this.total = total;
		this.success = success;
	}
	
	public ResponseList(T data, Integer total, BigDecimal invoiceTotal, BigDecimal payrollTotal, Boolean success) {
		this.data = data;
		this.total = total;
		this.invoiceTotal = invoiceTotal;
		this.payrollTotal = payrollTotal;
		this.success = success;
	}

	public T getData() {
		return data;
	}

	public void setData(T data) {
		this.data = data;
	}

	public Integer getTotal() {
		return total;
	}

	public void setTotal(Integer total) {
		this.total = total;
	}

	public BigDecimal getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(BigDecimal invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public BigDecimal getPayrollTotal() {
		return payrollTotal;
	}

	public void setPayrollTotal(BigDecimal payrollTotal) {
		this.payrollTotal = payrollTotal;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
