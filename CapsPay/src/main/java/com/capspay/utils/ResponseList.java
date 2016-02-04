package com.capspay.utils;

import java.io.Serializable;
import java.util.List;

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
	private T data;
	private List<T> dataList;
	private T dataTotals;
	private Boolean success;

	public ResponseList(T data, Integer total, Boolean success) {
		this.data = data;
		this.total = total;
		this.success = success;
	}
	
	public ResponseList(List<T> dataList, Integer total, T dataTotals, Boolean success) {
		this.setDataList(dataList);
		this.total = total;
		this.dataTotals = dataTotals;
		this.success = success;
	}

	public T getData() {
		return data;
	}

	public void setData(T data) {
		this.data = data;
	}

	public List<T> getDataList() {
		return dataList;
	}

	public void setDataList(List<T> dataList) {
		this.dataList = dataList;
	}

	public Integer getTotal() {
		return total;
	}

	public void setTotal(Integer total) {
		this.total = total;
	}

	public T getTotalsData() {
		return dataTotals;
	}

	public void setTotalsData(T totalsData) {
		this.dataTotals = totalsData;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
